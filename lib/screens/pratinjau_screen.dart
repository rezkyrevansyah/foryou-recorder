import 'package:flutter/material.dart';

import '../models/rekaman.dart';
import '../recorder/pratinjau_controller.dart';
import '../recorder/rekaman_repository.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_tokens.dart';
import '../util/format_rekaman.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/kartu_keadaan.dart';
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
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // Ikon dan judul rata kiri seperti di Figma, bukan di tengah seperti ikon bawaan AlertDialog.
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s16,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const Text('Hapus rekaman ini?'),
          ],
        ),
        content: const Text('Rekaman yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: AppSizes.tombolDialog),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: AppSizes.tombolDialog,
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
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
            ? 'Rekaman Tidak Ditemukan'
            : 'Pratinjau Rekaman';
        return PopScope(
          // Rekaman sedang dipindahkan atau dihapus: jangan keluar di tengah proses.
          canPop: !_c.sibuk,
          child: Scaffold(
            appBar: AppBar(
              title: Text(judul),
              leading: BackButton(
                // Saat menyimpan atau menghapus, tombol kembali tidak berbuat apa pun.
                onPressed: () {
                  if (!_c.sibuk) _tutup(HasilPratinjau.kembali);
                },
              ),
            ),
            body: SafeArea(child: _isi(context)),
          ),
        );
      },
    );
  }

  Widget _isi(BuildContext context) {
    switch (_c.status) {
      case StatusPratinjau.memuat:
        return const Center(child: CircularProgressIndicator());
      case StatusPratinjau.tidakDitemukan:
        return _TidakDitemukan(onKembali: () => _tutup(HasilPratinjau.kembali));
      case StatusPratinjau.gagalMuat:
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s12,
          ),
          child: KartuKeadaan(
            ikon: Icons.warning_amber_rounded,
            judul: 'Tidak dapat memuat',
            pesan: 'Data rekaman belum dapat dimuat. Silakan coba lagi.',
            labelAksi: 'Coba Lagi',
            onAksi: _c.muat,
          ),
        );
      case StatusPratinjau.siap:
        final r = _c.rekaman!;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s12,
          ),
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
        const BannerPesan(
          teks: 'Rekaman dihentikan karena ruang penyimpanan hampir penuh.',
          galat: false,
        ),
      widget.pemutarBuilder(context, r, _c.pemutarTidakBisa),
      const Align(
        alignment: Alignment.centerLeft,
        child: _PenandaBelumDisimpan(),
      ),
      _InformasiBerkas(rekaman: r),
      if (_c.galat != null)
        BannerPesan(teks: _c.galat!.teks(context.t), galat: true),
      FilledButton(
        onPressed: sibuk ? null : _simpan,
        child: Text(
          _c.aksi == AksiPratinjau.menyimpan
              ? 'Menyimpan…'
              : 'Simpan ke Galeri',
        ),
      ),
      Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: sibuk ? null : _c.bagikan,
              child: const Text('Bagikan'),
            ),
          ),
          Expanded(child: _TombolHapus(onPressed: sibuk ? null : _hapus)),
        ],
      ),
    ];
  }

  // Rekaman rusak tidak boleh diputar, dibagikan, atau disimpan (TB-08): hanya Hapus.
  List<Widget> _tampilanRusak(Rekaman r) => [
    const KartuKeadaan(
      ikon: Icons.warning_amber_rounded,
      judul: 'Rekaman Rusak',
      pesan: 'Rekaman ini tidak dapat diputar.',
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
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.error,
        foregroundColor: scheme.onError,
      ),
      onPressed: onPressed,
      child: const Text('Hapus'),
    );
  }
}

class _PenandaBelumDisimpan extends StatelessWidget {
  const _PenandaBelumDisimpan();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadius.circular(AppRadius.penuh),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s8,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.info_outline,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            'Belum disimpan',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _InformasiBerkas extends StatelessWidget {
  const _InformasiBerkas({required this.rekaman});

  final Rekaman rekaman;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget kolom(String label, String nilai) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Text(nilai, style: text.labelLarge),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.circular(AppRadius.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s12,
        children: [
          Text(rekaman.nama, style: text.titleMedium),
          Text(
            FormatRekaman.tanggalJam(rekaman.waktu, bahasa: context.kodeBahasa),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Row(
            spacing: AppSpacing.s8,
            children: [
              kolom(
                'Durasi',
                FormatRekaman.durasi(
                  rekaman.durasi,
                  tidakDiketahui: context.t.tidakDiketahui,
                ),
              ),
              kolom(
                'Ukuran',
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
                'Sumber suara',
                rekaman.sumber?.judul(context.t) ?? context.t.tidakDiketahui,
              ),
              kolom(
                'Kualitas',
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s12,
      ),
      child: KartuKeadaan(
        ikon: Icons.search,
        judul: 'Rekaman Tidak Ditemukan',
        pesan: 'Rekaman tidak ditemukan. Mungkin sudah disimpan atau dihapus.',
        labelAksi: 'Kembali ke Hasil Rekaman',
        onAksi: onKembali,
      ),
    );
  }
}
