import 'package:flutter/widgets.dart';

import '../models/rekaman.dart';
import '../recorder/pratinjau_controller.dart';
import '../recorder/rekaman_repository.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../util/format_rekaman.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/dialog_konfirmasi.dart';
import '../widgets/header_layar.dart';
import '../widgets/kartu_keadaan.dart';
import '../widgets/kolom_layar.dart';
import '../widgets/memuat.dart';
import '../widgets/pil_status.dart';
import '../widgets/tombol.dart';
import '../widgets/pemutar_video.dart';

typedef PemutarBuilder =
    Widget Function(
      BuildContext context,
      Rekaman rekaman,
      VoidCallback onGagal,
    );

/// Rute `/hasil/[id]` dan `/tidak-ditemukan` (F05).
class PratinjauScreen extends StatefulWidget {
  const PratinjauScreen({
    super.key,
    required this.id,
    required this.repo,
    this.otomatis = false,
    this.pemutarBuilder = pemutarBawaan,
  });

  final String id;
  final RekamanRepository repo;

  /// True bila rekaman berhenti sendiri karena ruang penyimpanan hampir penuh.
  final bool otomatis;
  final PemutarBuilder pemutarBuilder;

  static Widget pemutarBawaan(
    BuildContext context,
    Rekaman r,
    VoidCallback onGagal,
  ) => PemutarVideo(rekaman: r, onGagal: onGagal);

  @override
  State<PratinjauScreen> createState() => _PratinjauScreenState();
}

class _PratinjauScreenState extends State<PratinjauScreen> {
  late final PratinjauController _c = PratinjauController(
    widget.repo,
    widget.id,
  )..muat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tutup(HasilPratinjau hasil) => Navigator.of(context).pop(hasil);

  Future<void> _simpan() async {
    final hasil = await _c.simpanKeGaleri();
    if (hasil != null && mounted) _tutup(hasil);
  }

  Future<void> _hapus() async {
    final yakin = await tampilDialogKonfirmasi(
      context,
      ikon: AppIkon.hapus,
      judul: context.t.hapusRekamanJudul,
      isi: context.t.hapusRekamanIsi,
      labelBatal: context.t.batal,
      labelSetuju: context.t.hapus,
    );
    if (yakin != true || !mounted) return;
    final hasil = await _c.hapus();
    if (hasil != null && mounted) _tutup(hasil);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final judul = _c.status == StatusPratinjau.tidakDitemukan
            ? context.t.rekamanTidakDitemukanJudul
            : context.t.pratinjauRekamanJudul;
        return PopScope(
          // Rekaman sedang dipindahkan atau dihapus: jangan keluar di tengah proses.
          canPop: !_c.sibuk,
          child: ColoredBox(
            color: AppColors.kanvas,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeaderLayar(
                    judul: judul,
                    // Saat menyimpan atau menghapus, tombol kembali tidak berbuat apa pun.
                    onKembali: () {
                      if (!_c.sibuk) _tutup(HasilPratinjau.kembali);
                    },
                  ),
                  Expanded(child: _isi(context)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _isi(BuildContext context) {
    switch (_c.status) {
      case StatusPratinjau.memuat:
        return const Center(child: Memuat());
      case StatusPratinjau.tidakDitemukan:
        return _TidakDitemukan(onKembali: () => _tutup(HasilPratinjau.kembali));
      case StatusPratinjau.gagalMuat:
        return SingleChildScrollView(
          padding: KolomLayar.padding,
          child: KartuKeadaan(
            ikon: AppIkon.peringatan,
            judul: context.t.tidakDapatMemuat,
            pesan: context.t.dataRekamanGagalDimuat,
            labelAksi: context.t.cobaLagi,
            onAksi: _c.muat,
          ),
        );
      case StatusPratinjau.siap:
        final r = _c.rekaman!;
        return SingleChildScrollView(
          padding: KolomLayar.padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: _c.rusak ? _tampilanRusak(r) : _tampilanUtuh(r),
          ),
        );
    }
  }

  List<Widget> _tampilanUtuh(Rekaman r) {
    final sibuk = _c.sibuk;
    return [
      if (widget.otomatis)
        BannerPesan(teks: context.t.rekamanDihentikanRuang, galat: false),
      widget.pemutarBuilder(context, r, _c.pemutarTidakBisa),
      Align(
        alignment: Alignment.centerLeft,
        child: PilStatus(
          nada: NadaStatus.peringatan,
          teks: context.t.belumDisimpan,
        ),
      ),
      _InformasiBerkas(rekaman: r),
      if (_c.galat != null)
        BannerPesan(teks: _c.galat!.teks(context.t), galat: true),
      Tombol(
        onPressed: sibuk ? null : _simpan,
        label: _c.aksi == AksiPratinjau.menyimpan
            ? context.t.menyimpan
            : context.t.simpanKeGaleri,
      ),
      Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: Tombol(
              gaya: GayaTombol.garis,
              onPressed: sibuk ? null : _c.bagikan,
              label: context.t.bagikan,
            ),
          ),
          Expanded(child: _TombolHapus(onPressed: sibuk ? null : _hapus)),
        ],
      ),
    ];
  }

  // Rekaman rusak tidak boleh diputar, dibagikan, atau disimpan (TB-08): hanya Hapus.
  List<Widget> _tampilanRusak(Rekaman r) => [
    KartuKeadaan(
      ikon: AppIkon.peringatan,
      judul: context.t.rekamanRusakJudul,
      pesan: context.t.rekamanTidakDapatDiputar,
    ),
    _InformasiBerkas(rekaman: r),
    if (_c.galat != null)
      BannerPesan(teks: _c.galat!.teks(context.t), galat: true),
    _TombolHapus(onPressed: _c.sibuk ? null : _hapus),
  ];
}

class _TombolHapus extends StatelessWidget {
  const _TombolHapus({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tombol(
    gaya: GayaTombol.bahayaLembut,
    onPressed: onPressed,
    label: context.t.hapus,
  );
}

class _InformasiBerkas extends StatelessWidget {
  const _InformasiBerkas({required this.rekaman});

  final Rekaman rekaman;

  @override
  Widget build(BuildContext context) {
    Widget kolom(String label, String nilai) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.kecil),
          Text(nilai, style: AppText.label),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.permukaan,
        borderRadius: AppRadius.circular(AppRadius.r16),
        border: Border.all(color: AppColors.garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s12,
        children: [
          Text(rekaman.nama, style: AppText.sub),
          Text(
            FormatRekaman.tanggalJam(rekaman.waktu, bahasa: context.kodeBahasa),
            style: AppText.isi,
          ),
          Row(
            spacing: AppSpacing.s8,
            children: [
              kolom(
                context.t.durasiLabel,
                FormatRekaman.durasi(
                  rekaman.durasi,
                  tidakDiketahui: context.t.tidakDiketahui,
                ),
              ),
              kolom(
                context.t.ukuranLabel,
                FormatRekaman.ukuran(
                  rekaman.ukuranBytes,
                  bahasa: context.kodeBahasa,
                ),
              ),
            ],
          ),
          Row(
            spacing: AppSpacing.s8,
            children: [
              kolom(
                context.t.sumberSuaraLabel,
                rekaman.sumber?.judul(context.t) ?? context.t.tidakDiketahui,
              ),
              kolom(
                context.t.kualitasLabel,
                rekaman.preset?.ringkas(context.t) ?? context.t.tidakDiketahui,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TidakDitemukan extends StatelessWidget {
  const _TidakDitemukan({required this.onKembali});

  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: KolomLayar.padding,
      child: KartuKeadaan(
        ikon: AppIkon.cari,
        judul: context.t.rekamanTidakDitemukanJudul,
        pesan: context.t.rekamanTidakDitemukanPesan,
        labelAksi: context.t.kembaliKeHasil,
        onAksi: onKembali,
      ),
    );
  }
}
