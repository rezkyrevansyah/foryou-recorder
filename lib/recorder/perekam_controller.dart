import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';
import 'pengaturan_controller.dart';
import 'perekam_platform.dart';

enum FasePerekam { siap, menyiapkan, hitungMundur, merekam, dijeda }

/// Pesan di Beranda. Teks persis mengikuti PRD F01 dan F02 dan ada di `lib/l10n`.
enum PesanPerekam {
  izinLayarDitolak(galat: true),
  ruangKurang(galat: true),
  terlaluSingkat(galat: false),
  gagalMulai(galat: true),
  kualitasDisesuaikan(galat: false),
  notifikasiMati(galat: false),
  izinMikrofonDitolak(galat: true),
  // ponytail: PRD hanya menulis pesan untuk mikrofon. Pesan izin audio sepadan untuk suara internal,
  // yang menurut API Android juga memerlukan izin audio.
  izinAudioDitolak(galat: true);

  const PesanPerekam({required this.galat});

  /// True memakai warna galat, false memakai warna informasi.
  final bool galat;
}

/// Rekaman yang baru selesai, siap ditampilkan di Hasil Rekaman.
class RekamanSelesai {
  const RekamanSelesai({
    required this.id,
    required this.durasi,
    required this.ukuranBytes,
    required this.sumber,
    required this.otomatis,
  });

  final String id;
  final Duration durasi;
  final int ukuranBytes;
  final String sumber;

  /// True bila berhenti sendiri karena ruang penyimpanan hampir penuh.
  final bool otomatis;
}

/// Mengatur alur Mulai Rekam: izin, hitung mundur, lalu perekaman, serta status yang tampil di Beranda.
class PerekamController extends ChangeNotifier {
  PerekamController(
    this._platform,
    this.pengaturan, {
    this.jedaHitung = const Duration(seconds: 1),
  }) {
    // Pengaturan berubah (misalnya kualitas): Beranda ikut memperbarui keterangannya.
    pengaturan.addListener(_beri);
  }

  final PerekamPlatform _platform;
  final PengaturanController pengaturan;
  final Duration jedaHitung;

  /// Preset yang dipakai sesi yang sedang berjalan. Diambil saat Mulai Rekam supaya
  /// perubahan di Pengaturan baru berlaku untuk rekaman berikutnya (PRD F06).
  PresetKualitas? _presetSesi;

  PresetKualitas get preset => fase == FasePerekam.siap
      ? pengaturan.preset
      : (_presetSesi ?? pengaturan.preset);

  FasePerekam fase = FasePerekam.siap;
  SumberSuara sumber = SumberSuara.suaraInternal;
  Duration durasi = Duration.zero;
  int angkaHitung = 3;
  PesanPerekam? pesan;

  /// Teks notifikasi sesuai bahasa yang dipilih. Diisi layar sebelum perekaman dimulai.
  TeksNotifikasi? teksNotifikasi;
  RekamanSelesai? rekamanTerakhir;

  /// False bila Android di bawah 10, saat Suara internal tidak tersedia.
  bool suaraInternalTersedia = true;

  /// True selama perintah Jeda, Lanjut, atau Berhenti sedang dikirim. Tombolnya nonaktif (PRD Bagian 7).
  bool sedangMemproses = false;

  /// False bila ruang kosong di bawah batas minimal, saat tombol Mulai Rekam nonaktif (TB-09).
  bool ruangCukup = true;

  /// Batas ruang kosong untuk mulai merekam: 200 MB (PRD).
  static const ruangMinimalBytes = 200 * 1024 * 1024;

  StreamSubscription<Map<String, Object?>>? _langganan;
  bool _notifikasiMati = false;
  bool _dibuang = false;

  bool get sedangBerjalan =>
      fase == FasePerekam.merekam || fase == FasePerekam.dijeda;

  Future<void> mulaiMemantau() async {
    // Galat pada aliran acara tidak boleh mematikan aplikasi. Keadaan berikutnya datang dari acara lain.
    _langganan = _platform.acara.listen(_tangani, onError: (Object _) {});
    try {
      await pengaturan.muat();
      sumber = pengaturan.sumber;
      final versi = await _platform.versiAndroid();
      if (versi < 29) {
        suaraInternalTersedia = false;
        if (sumber == SumberSuara.suaraInternal) sumber = SumberSuara.mikrofon;
      }
      // Pulihkan keadaan bila aplikasi dibuka lagi saat rekaman masih berjalan.
      final s = await _platform.status();
      _terapkanStatus(
        s['status'] as String?,
        (s['durasiMs'] as num?)?.toInt() ?? 0,
      );
      final tertunda = await _platform.hasilTertunda();
      if (tertunda != null) _tangani(tertunda);
      await segarkanRuang();
    } on Object {
      // Saluran native tidak menjawab: Beranda tetap tampil dengan nilai bawaan.
    }
    _beri();
  }

  /// Membaca ruang kosong. Gagal membaca dianggap cukup, karena native tetap memeriksa saat mulai.
  Future<void> segarkanRuang() async {
    bool cukup;
    try {
      final bebas = await _platform.ruangKosong();
      cukup = bebas == null || bebas >= ruangMinimalBytes;
    } on Object {
      cukup = true;
    }
    if (cukup == ruangCukup) return;
    ruangCukup = cukup;
    _beri();
  }

  void pilihSumber(SumberSuara baru) {
    if (fase != FasePerekam.siap) return;
    sumber = baru;
    pengaturan.ingatSumber(baru);
    if (pesan == PesanPerekam.izinMikrofonDitolak ||
        pesan == PesanPerekam.izinAudioDitolak) {
      pesan = null;
    }
    _beri();
  }

  void tutupPesan() {
    pesan = null;
    _beri();
  }

  Future<void> mulai() async {
    if (fase != FasePerekam.siap) return;
    pesan = null;
    _notifikasiMati = false;
    _presetSesi = pengaturan.preset;
    fase = FasePerekam.menyiapkan;
    _beri();
    try {
      await _jalankanSesi(_presetSesi!);
    } on Object {
      // Saluran native gagal menjawab: kembali ke Beranda dengan pesan, jangan tertahan di "menyiapkan".
      if (_dibuang) return;
      fase = FasePerekam.siap;
      pesan = PesanPerekam.gagalMulai;
      _beri();
    }
  }

  Future<void> _jalankanSesi(PresetKualitas preset) async {
    final siap = await _platform.siapkan(sumber);
    if (!siap.ok) {
      if (siap.kode == 'ruang_kurang') ruangCukup = false;
      fase = FasePerekam.siap;
      pesan = _pesanDariKode(siap.kode);
      _beri();
      return;
    }
    _notifikasiMati = !siap.notifikasiAktif;

    if (pengaturan.hitungMundur) {
      fase = FasePerekam.hitungMundur;
      for (var n = 3; n >= 1; n--) {
        angkaHitung = n;
        _beri();
        await Future<void>.delayed(jedaHitung);
        if (_dibuang) return;
      }
    }

    final berhasil = await _platform.mulai(preset, teksNotifikasi);
    if (!berhasil) {
      fase = FasePerekam.siap;
      pesan = PesanPerekam.gagalMulai;
      _beri();
      return;
    }
    // Menunggu acara status dari layanan, lalu aplikasi ke latar belakang (PRD F01).
    await _platform.kePutuskanLatarBelakang();
  }

  Future<void> jeda() => _kirimAksi(_platform.jeda);
  Future<void> lanjut() => _kirimAksi(_platform.lanjut);
  Future<void> berhenti() => _kirimAksi(_platform.berhenti);

  // Satu perintah pada satu waktu: ketukan ganda tidak mengirim dua perintah. Hasilnya datang sebagai
  // acara status dari layanan, jadi kegagalan kirim cukup membuka kembali tombolnya.
  Future<void> _kirimAksi(Future<void> Function() perintah) async {
    if (sedangMemproses) return;
    sedangMemproses = true;
    _beri();
    try {
      await perintah();
    } on Object {
      // Tidak ada yang perlu diubah: keadaan sebenarnya menunggu acara dari layanan.
    } finally {
      sedangMemproses = false;
      _beri();
    }
  }

  PesanPerekam _pesanDariKode(String? kode) => switch (kode) {
    'izin_layar_ditolak' => PesanPerekam.izinLayarDitolak,
    'ruang_kurang' => PesanPerekam.ruangKurang,
    'izin_mikrofon_ditolak' => PesanPerekam.izinMikrofonDitolak,
    'izin_audio_ditolak' => PesanPerekam.izinAudioDitolak,
    _ => PesanPerekam.gagalMulai,
  };

  void _terapkanStatus(String? status, int durasiMs) {
    durasi = Duration(milliseconds: durasiMs);
    fase = switch (status) {
      'merekam' => FasePerekam.merekam,
      'dijeda' => FasePerekam.dijeda,
      _ =>
        fase == FasePerekam.merekam || fase == FasePerekam.dijeda
            ? FasePerekam.siap
            : fase,
    };
  }

  void _tangani(Map<String, Object?> e) {
    try {
      _proses(e);
    } on Object {
      // Acara tidak lengkap dari native: jangan biarkan layar tertahan di keadaan merekam.
      fase = FasePerekam.siap;
      durasi = Duration.zero;
    }
    _beri();
  }

  void _proses(Map<String, Object?> e) {
    switch (e['tipe']) {
      case 'status':
        final awal = fase;
        _terapkanStatus(
          e['status'] as String?,
          (e['durasiMs'] as num?)?.toInt() ?? 0,
        );
        if (awal != FasePerekam.merekam && awal != FasePerekam.dijeda) {
          if (e['disesuaikan'] == true) {
            pesan = PesanPerekam.kualitasDisesuaikan;
          } else if (_notifikasiMati) {
            pesan = PesanPerekam.notifikasiMati;
          }
        }
      case 'tik':
        durasi = Duration(milliseconds: (e['durasiMs'] as num).toInt());
      case 'selesai':
        fase = FasePerekam.siap;
        rekamanTerakhir = RekamanSelesai(
          id: e['id'] as String,
          durasi: Duration(milliseconds: (e['durasiMs'] as num).toInt()),
          ukuranBytes: (e['ukuranBytes'] as num).toInt(),
          sumber: e['sumber'] as String,
          otomatis: e['alasan'] == 'ruang_penuh',
        );
        durasi = Duration.zero;
        pesan =
            null; // Pesan sesi lama (mis. kualitas disesuaikan) tidak relevan lagi.
        unawaited(segarkanRuang());
      case 'terlalu_singkat':
        fase = FasePerekam.siap;
        durasi = Duration.zero;
        pesan = PesanPerekam.terlaluSingkat;
        unawaited(segarkanRuang());
      case 'galat':
        fase = FasePerekam.siap;
        durasi = Duration.zero;
        pesan = PesanPerekam.gagalMulai;
    }
  }

  void _beri() {
    if (!_dibuang) notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    pengaturan.removeListener(_beri);
    _langganan?.cancel();
    super.dispose();
  }
}
