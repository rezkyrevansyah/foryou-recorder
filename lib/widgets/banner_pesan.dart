import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Pesan galat atau informasi di Beranda (Figma: banner di bawah panel Siap merekam).
class BannerPesan extends StatelessWidget {
  const BannerPesan({super.key, required this.teks, required this.galat});

  final String teks;
  final bool galat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final latar = galat ? scheme.errorContainer : scheme.primaryContainer;
    final isi = galat ? scheme.onErrorContainer : scheme.onPrimaryContainer;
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
          spacing: AppSpacing.s12,
          children: [
            ExcludeSemantics(
              child: Icon(
                galat ? Icons.warning_amber_rounded : Icons.info_outline,
                size: 20,
                color: galat ? scheme.error : scheme.primary,
              ),
            ),
            Expanded(
              child: Text(
                teks,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: isi),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
