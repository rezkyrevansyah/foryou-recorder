import 'package:flutter/material.dart';

import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_tokens.dart';

/// Ringkasan sumber suara dan kualitas yang dipakai sesi rekaman (Figma: "Pengaturan sesi").
class KartuSesi extends StatelessWidget {
  const KartuSesi({super.key, required this.sumber, required this.preset});

  final SumberSuara sumber;
  final PresetKualitas preset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.circular(AppRadius.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Text(
            context.t.sumberSuaraLabel,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Text(sumber.judul(context.t), style: text.labelLarge),
          Text(
            preset.ringkas(context.t),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
