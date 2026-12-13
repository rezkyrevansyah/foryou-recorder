import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Kartu yang membuka layar lain (komponen Figma "Tautan tentang").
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.circular(AppRadius.r16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                ExcludeSemantics(
                  child: Icon(ikon, size: 24, color: scheme.primary),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(judul, style: text.labelLarge),
                      Text(
                        keterangan,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
