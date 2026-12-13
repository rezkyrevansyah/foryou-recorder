import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Eyebrow, judul besar, dan keterangan di atas layar (Figma: "Pengantar").
class PengantarLayar extends StatelessWidget {
  const PengantarLayar({
    super.key,
    required this.eyebrow,
    required this.judul,
    this.keterangan,
  });

  final String eyebrow;
  final String judul;
  final String? keterangan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s4,
      children: [
        Text(eyebrow, style: text.labelSmall?.copyWith(color: scheme.primary)),
        Semantics(header: true, child: Text(judul, style: text.headlineLarge)),
        if (keterangan != null)
          Text(
            keterangan!,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }
}
