import 'package:flutter/material.dart' show RefreshIndicator;
import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../models/rekaman.dart';
import '../recorder/daftar_rekaman_controller.dart';
import '../recorder/rekaman_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/item_rekaman.dart';
import '../widgets/kartu_keadaan.dart';
import '../widgets/kolom_layar.dart';
import '../widgets/memuat.dart';
import '../widgets/pengantar_layar.dart';
import '../widgets/tombol.dart';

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
          color: AppColors.tinta,
          backgroundColor: AppColors.permukaan,
          child: ListView(
            // Selalu bisa ditarik, termasuk saat isi lebih pendek dari layar.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: KolomLayar.padding,
            children: [
              PengantarLayar(
                eyebrow: context.t.eyebrowPenyimpananLokal,
                judul: context.t.hasilRekamanJudul,
                keterangan: tampilItem
                    ? context.t.jumlahRekamanDiAplikasi(items.length)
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
            child: Center(child: Memuat()),
          ),
        ];
      case StatusDaftar.gagal:
        return [
          KartuKeadaan(
            ikon: AppIkon.peringatan,
            judul: context.t.tidakDapatMemuat,
            pesan: context.t.dataRekamanGagalDimuat,
            labelAksi: context.t.cobaLagi,
            onAksi: daftar.muat,
          ),
          const SizedBox(height: AppSpacing.s16),
          Center(
            child: Tombol(
              label: context.t.keBeranda,
              gaya: GayaTombol.teks,
              onPressed: onKeBeranda,
            ),
          ),
        ];
      case StatusDaftar.siap:
        if (!tampilItem) {
          return [
            KartuKeadaan(
              ikon: AppIkon.video,
              judul: context.t.belumAdaRekamanJudul,
              pesan: context.t.belumAdaRekamanPesan,
              labelAksi: context.t.keBeranda,
              onAksi: onKeBeranda,
            ),
          ];
        }
        return [
          BannerPesan(teks: context.t.catatanHasil, galat: false),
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
