import 'package:flutter/material.dart';

import '../l10n/konteks.dart';
import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/catatan_privasi.dart';
import '../widgets/kartu_sesi.dart';
import '../widgets/pengantar_layar.dart';

/// Beranda saat hitung mundur 3, 2, 1 sebelum merekam (Figma: Hitung mundur).
class HitungMundurView extends StatelessWidget {
  const HitungMundurView({
    super.key,
    required this.angka,
    required this.sumber,
    required this.preset,
  });

  final int angka;
  final SumberSuara sumber;
  final PresetKualitas preset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warna = scheme.onPrimaryContainer;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          PengantarLayar(
            eyebrow: context.t.eyebrowPerekamanLayar,
            judul: context.t.hitungMundurJudul,
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s20,
              vertical: AppSpacing.s16,
            ),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: AppRadius.circular(AppRadius.r28),
            ),
            child: Column(
              spacing: AppSpacing.s12,
              children: [
                Text(
                  context.t.mulaiDalam,
                  style: text.labelSmall?.copyWith(color: warna),
                ),
                Semantics(
                  liveRegion: true,
                  label: context.t.mulaiDalamAngka(angka),
                  child: ExcludeSemantics(
                    child: Container(
                      width: 128,
                      height: 128,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$angka',
                        style: AppTextStyles.timer.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  context.t.perekamanSegeraMulai,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: warna),
                ),
              ],
            ),
          ),
          KartuSesi(sumber: sumber, preset: preset),
          const CatatanPrivasi(),
        ],
      ),
    );
  }
}
