import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// Pesan galat atau informasi: baris datar berlatar lembut dengan ikon kecil.
class BannerPesan extends StatelessWidget {
  const BannerPesan({super.key, required this.teks, required this.galat});

  final String teks;
  final bool galat;

  @override
  Widget build(BuildContext context) {
    final latar = galat ? AppColors.merahLembut : AppColors.permukaanRedup;
    final isi = galat ? AppColors.merahTeks : AppColors.teksKedua;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: latar,
          borderRadius: AppRadius.circular(AppRadius.r16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: ExcludeSemantics(
                child: Icon(
                  galat ? AppIkon.peringatan : AppIkon.info,
                  size: 18,
                  color: isi,
                ),
              ),
            ),
            Expanded(
              child: Text(
                teks,
                style: AppText.kecil.copyWith(
                  color: isi,
                  fontSize: 14,
                  height: 20 / 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
