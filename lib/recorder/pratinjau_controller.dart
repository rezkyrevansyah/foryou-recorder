import 'package:flutter/foundation.dart';

import '../models/rekaman.dart';
import 'rekaman_repository.dart';

/// Hasil tindakan yang dikembalikan ke layar sebelumnya saat Pratinjau ditutup.
enum HasilPratinjau { disimpan, dihapus, kembali }

enum StatusPratinjau { memuat, siap, tidakDitemukan, gagalMuat }

enum AksiPratinjau { tidak, menyimpan, menghapus, membagikan }

/// Alur satu rekaman di Pratinjau (PRD F05): memuat, menyimpan ke galeri, membagikan, dan menghapus.
/// Semua kegagalan, termasuk yang tak terduga, berakhir sebagai pesan dan tombol yang aktif kembali.
class PratinjauController extends ChangeNotifier {
  PratinjauController(this._repo, this.id);

  final RekamanRepository _repo;
  final String id;

  static const pesanGagalSimpan =
      'Rekaman belum dapat disimpan ke galeri. Rekaman tetap aman di aplikasi.';
  // ponytail: PRD tidak menulis pesan gagal hapus dan gagal bagikan. Dua teks ini mengikuti gaya pesan PRD.
  static const pesanGagalHapus =
      'Rekaman belum dapat dihapus. Silakan coba lagi.';
  static const pesanGagalBagikan =
      'Rekaman belum dapat dibagikan. Silakan coba lagi.';

  StatusPratinjau status = StatusPratinjau.memuat;
  AksiPratinjau aksi = AksiPratinjau.tidak;
  Rekaman? rekaman;
  String? galat;

  bool _pemutarGagal = false;
  bool _dibuang = false;

  /// Tombol tindakan nonaktif selama permintaan diproses (PRD Bagian 7).
  bool get sibuk => aksi != AksiPratinjau.tidak;

  /// Rusak menurut native, atau pemutar tidak sanggup membukanya. Keduanya diperlakukan sama (TB-08).
  bool get rusak => (rekaman?.rusak ?? false) || _pemutarGagal;

  Future<void> muat() async {
    status = StatusPratinjau.memuat;
    _beri();
    try {
      rekaman = await _repo.detail(id);
      status = rekaman == null
          ? StatusPratinjau.tidakDitemukan
          : StatusPratinjau.siap;
    } on GalatRekaman catch (e) {
      status = e.kode == 'tidak_ditemukan'
          ? StatusPratinjau.tidakDitemukan
          : StatusPratinjau.gagalMuat;
    } on Object {
      status = StatusPratinjau.gagalMuat;
    }
    _beri();
  }

  /// Dipanggil pemutar bila berkas tidak dapat dibuka.
  void pemutarTidakBisa() {
    if (_pemutarGagal) return;
    _pemutarGagal = true;
    _beri();
  }

  /// Hasil bila Pratinjau harus ditutup, null bila tetap di layar ini.
  Future<HasilPratinjau?> simpanKeGaleri() async {
    final ok = await _jalankan(
      AksiPratinjau.menyimpan,
      pesanGagalSimpan,
      () => _repo.simpanKeGaleri(id),
    );
    return ok ? HasilPratinjau.disimpan : null;
  }

  Future<HasilPratinjau?> hapus() async {
    final ok = await _jalankan(
      AksiPratinjau.menghapus,
      pesanGagalHapus,
      () => _repo.hapus(id),
    );
    return ok ? HasilPratinjau.dihapus : null;
  }

  Future<void> bagikan() async {
    await _jalankan(
      AksiPratinjau.membagikan,
      pesanGagalBagikan,
      () => _repo.bagikan(id),
    );
    // Menu bagikan sistem sudah terbuka: tombol aktif lagi walau berhasil.
    if (aksi == AksiPratinjau.membagikan) {
      aksi = AksiPratinjau.tidak;
      _beri();
    }
  }

  /// Menjalankan [kerja]. Pada keberhasilan, [aksi] sengaja dibiarkan aktif agar tombol tetap
  /// nonaktif sampai layar ditutup. Pada kegagalan, tombol aktif kembali dan [galat] terisi.
  Future<bool> _jalankan(
    AksiPratinjau jenis,
    String pesanGagal,
    Future<void> Function() kerja,
  ) async {
    if (sibuk) return false;
    aksi = jenis;
    galat = null;
    _beri();
    try {
      await kerja();
      return true;
    } on GalatRekaman catch (e) {
      aksi = AksiPratinjau.tidak;
      final hilang = e.kode == 'tidak_ditemukan';
      final berubahRusak =
          e.kode == 'rusak' && jenis != AksiPratinjau.menghapus;
      if (hilang || berubahRusak) {
        await muat(); // tampilan menyesuaikan: tidak ditemukan atau Rusak
      } else {
        galat = pesanGagal;
        _beri();
      }
    } on Object {
      aksi = AksiPratinjau.tidak;
      galat = pesanGagal;
      _beri();
    }
    return false;
  }

  void _beri() {
    if (!_dibuang) notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}
