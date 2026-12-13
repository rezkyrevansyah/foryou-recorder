import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'kotak_ikon.dart';
import 'tekan.dart';

/// Baris yang membuka layar lain. Dipakai di dalam `GrupBaris`.
class KartuTautan extends StatelessWidget {
  const KartuTautan({
    super.key,
    required this.ikon,
    required this.judul,
    required this.keterangan,
    required this.onTap,
  });

  final IconData ikon;
  final String judul;
  final String keterangan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tekan(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            KotakIkon(ikon: ikon),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: AppText.label),
                  Text(keterangan, style: AppText.kecil),
                ],
              ),
            ),
            const ExcludeSemantics(
              child: Icon(
                AppIkon.panahKanan,
                size: 18,
                color: AppColors.teksRedup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
