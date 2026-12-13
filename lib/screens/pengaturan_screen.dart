import 'package:flutter/material.dart';

import '../models/bahasa_aplikasi.dart';
import '../models/preset_kualitas.dart';
import '../recorder/pengaturan_controller.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/kartu_sakelar.dart';
import '../widgets/kartu_tautan.dart';
import '../widgets/pengantar_layar.dart';
import '../widgets/pilihan_radio.dart';

/// Rute `/pengaturan` (F06). Perubahan tersimpan begitu dipilih.
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({
    super.key,
    required this.controller,
    required this.onBukaTentang,
  });

  final PengaturanController controller;
  final VoidCallback onBukaTentang;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            PengantarLayar(
              eyebrow: context.t.eyebrowPreferensi,
              judul: context.t.pengaturanJudul,
              keterangan: context.t.pengaturanKeterangan,
            ),
            if (controller.gagalSimpan)
              BannerPesan(
                teks: context.t.pesanPengaturanGagalSimpan,
                galat: true,
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    context.t.kualitasRekaman,
                    style: text.titleMedium,
                  ),
                ),
                for (final preset in PresetKualitas.values)
                  PilihanRadio(
                    key: ValueKey('preset-${preset.name}'),
                    judul: preset.judul(context.t),
                    keterangan:
                        '${preset.rincian} · ${preset.perkiraanUkuran(context.t)}',
                    ikon: Icons.speed,
                    terpilih: controller.preset == preset,
                    onTap: () => controller.ubahPreset(preset),
                  ),
                Text(
                  context.t.ukuranBergantung,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            KartuSakelar(
              judul: context.t.hitungMundurKartuJudul,
              keterangan: context.t.hitungMundurKartuKet,
              nilai: controller.hitungMundur,
              onUbah: controller.ubahHitungMundur,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                Semantics(
                  header: true,
                  child: Text(context.t.bahasaJudul, style: text.titleMedium),
                ),
                for (final bahasa in BahasaAplikasi.values)
                  PilihanRadio(
                    key: ValueKey('bahasa-${bahasa.name}'),
                    judul: bahasa.nama(context.t),
                    keterangan: bahasa.keterangan(context.t),
                    ikon: Icons.language,
                    terpilih: controller.bahasa == bahasa,
                    onTap: () => controller.ubahBahasa(bahasa),
                  ),
              ],
            ),
            KartuTautan(
              ikon: Icons.info_outline,
              judul: context.t.tentangTautanJudul,
              keterangan: context.t.tentangTautanKet,
              onTap: onBukaTentang,
            ),
          ],
        ),
      ),
    );
  }
}
