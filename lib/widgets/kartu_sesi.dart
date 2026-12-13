import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// Ringkasan sumber suara dan kualitas yang dipakai sesi rekaman.
class KartuSesi extends StatelessWidget {
  const KartuSesi({super.key, required this.sumber, required this.preset});

  final SumberSuara sumber;
  final PresetKualitas preset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: AppColors.permukaan,
        borderRadius: AppRadius.circular(AppRadius.r16),
        border: Border.all(color: AppColors.garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t.sumberSuaraLabel, style: AppText.kecil),
          Text(sumber.judul(context.t), style: AppText.label),
          const SizedBox(height: AppSpacing.s4),
          Text(preset.ringkas(context.t), style: AppText.kecil),
        ],
      ),
    );
  }
}
