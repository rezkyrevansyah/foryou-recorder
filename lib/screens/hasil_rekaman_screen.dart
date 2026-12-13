import 'package:flutter/material.dart';

import '../models/rekaman.dart';
import '../recorder/daftar_rekaman_controller.dart';
import '../recorder/rekaman_repository.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/item_rekaman.dart';
import '../widgets/kartu_keadaan.dart';
import '../widgets/pengantar_layar.dart';

/// Rute `/hasil` (F04): rekaman `Belum Disimpan` dan `Rusak`, terbaru di atas.
class HasilRekamanScreen extends StatelessWidget {
  const HasilRekamanScreen({
    super.key,
    required this.daftar,
    required this.repo,
    required this.onBukaRekaman,
    required this.onKeBeranda,
  });

  final DaftarRekamanController daftar;
  final RekamanRepository repo;
  final ValueChanged<Rekaman> onBukaRekaman;
  final VoidCallback onKeBeranda;

  static const catatan =
      'Rekaman di sini belum ada di galeri dan akan hilang bila aplikasi dihapus atau datanya dibersihkan.';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: daftar,
      builder: (context, _) {
        final items = daftar.rekaman;
        final tampilItem =
            daftar.status == StatusDaftar.siap && items.isNotEmpty;
        return RefreshIndicator(
          onRefresh: daftar.muat,
          child: ListView(
            // Selalu bisa ditarik, termasuk saat isi lebih pendek dari layar.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s20,
              vertical: AppSpacing.s12,
            ),
            children: [
              PengantarLayar(
                eyebrow: 'PENYIMPANAN LOKAL',
                judul: 'Hasil Rekaman',
                keterangan: tampilItem
                    ? '${items.length} rekaman di aplikasi'
                    : null,
              ),
              const SizedBox(height: AppSpacing.s16),
              ..._isi(context, tampilItem, items),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _isi(
    BuildContext context,
    bool tampilItem,
    List<Rekaman> items,
  ) {
    switch (daftar.status) {
      case StatusDaftar.memuat:
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.s40),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      case StatusDaftar.gagal:
        return [
          KartuKeadaan(
            ikon: Icons.warning_amber_rounded,
            judul: 'Tidak dapat memuat',
            pesan: 'Data rekaman belum dapat dimuat. Silakan coba lagi.',
            labelAksi: 'Coba Lagi',
            onAksi: daftar.muat,
          ),
          const SizedBox(height: AppSpacing.s16),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: onKeBeranda,
              child: const Text('Ke Beranda'),
            ),
          ),
        ];
      case StatusDaftar.siap:
        if (!tampilItem) {
          return [
            KartuKeadaan(
              ikon: Icons.video_library_outlined,
              judul: 'Belum ada rekaman',
              pesan: 'Belum ada rekaman. Mulai merekam dari Beranda.',
              labelAksi: 'Ke Beranda',
              onAksi: onKeBeranda,
            ),
          ];
        }
        return [
          const BannerPesan(teks: catatan, galat: false),
          const SizedBox(height: AppSpacing.s16),
          for (final r in items) ...[
            ItemRekaman(
              key: ValueKey('rekaman-${r.id}'),
              rekaman: r,
              repo: repo,
              onTap: () => onBukaRekaman(r),
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
        ];
    }
  }
}
