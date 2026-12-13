import 'package:flutter/material.dart';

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

  static const pesanGagalSimpan =
      'Pengaturan belum dapat disimpan. Silakan coba lagi.';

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
            const PengantarLayar(
              eyebrow: 'PREFERENSI REKAMAN',
              judul: 'Pengaturan',
              keterangan:
                  'Perubahan tersimpan otomatis dan berlaku untuk rekaman berikutnya.',
            ),
            if (controller.gagalSimpan)
              const BannerPesan(teks: pesanGagalSimpan, galat: true),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                Semantics(
                  header: true,
                  child: Text('Kualitas rekaman', style: text.titleMedium),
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
                  'Ukuran sebenarnya bergantung pada isi rekaman.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            KartuSakelar(
              judul: 'Hitung mundur 3 detik',
              keterangan: 'Sebelum perekaman dimulai.',
              nilai: controller.hitungMundur,
              onUbah: controller.ubahHitungMundur,
            ),
            KartuTautan(
              ikon: Icons.info_outline,
              judul: 'Tentang dan Catatan',
              keterangan: 'Versi, privasi, dan batasan perekaman',
              onTap: onBukaTentang,
            ),
          ],
        ),
      ),
    );
  }
}
