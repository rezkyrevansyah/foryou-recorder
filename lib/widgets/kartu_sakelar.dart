import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Kartu dengan sakelar hidup/mati (komponen Figma "Sakelar pengaturan").
/// Seluruh kartu dapat diketuk dan dibaca pembaca layar sebagai satu sakelar.
class KartuSakelar extends StatelessWidget {
  const KartuSakelar({
    super.key,
    required this.judul,
    required this.keterangan,
    required this.nilai,
    required this.onUbah,
  });

  final String judul;
  final String keterangan;
  final bool nilai;
  final ValueChanged<bool> onUbah;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        toggled: nilai,
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: AppRadius.circular(AppRadius.r16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onUbah(!nilai),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s4,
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
                    child: Switch(
                      value: nilai,
                      onChanged: onUbah,
                      thumbIcon: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.selected)
                            ? const Icon(Icons.check)
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
