import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Kartu pilihan tunggal (komponen Figma "Pilihan radio"): terpilih, biasa, atau nonaktif.
/// Seluruh kartu dapat diketuk dan dibaca pembaca layar sebagai satu pilihan.
class PilihanRadio extends StatelessWidget {
  const PilihanRadio({
    super.key,
    required this.judul,
    required this.keterangan,
    required this.terpilih,
    required this.onTap,
    this.ikon,
  });

  final String judul;
  final String keterangan;
  final bool terpilih;
  final IconData? ikon;

  /// Null membuat kartu nonaktif.
  final VoidCallback? onTap;

  static const _redup = 0.5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final aktif = onTap != null;
    final warnaJudul = terpilih
        ? scheme.onPrimaryContainer
        : (aktif ? scheme.onSurface : scheme.onSurfaceVariant);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: terpilih,
      enabled: aktif,
      button: true,
      child: Material(
        color: terpilih ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: AppRadius.circular(AppRadius.r16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          // Saat nonaktif hanya ikon dan lingkaran yang diredupkan. Teks tetap terbaca karena memuat alasannya.
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              children: [
                if (ikon != null) ...[
                  ExcludeSemantics(
                    child: Opacity(
                      opacity: aktif ? 1 : _redup,
                      child: Icon(
                        ikon,
                        size: 24,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        judul,
                        style: text.labelLarge?.copyWith(color: warnaJudul),
                      ),
                      Text(
                        keterangan,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Opacity(
                  opacity: aktif ? 1 : _redup,
                  child: _Radio(terpilih: terpilih),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.terpilih});

  final bool terpilih;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: terpilih ? scheme.primary : null,
          border: Border.all(
            color: terpilih ? scheme.primary : scheme.outline,
            width: 1.5,
          ),
        ),
        child: terpilih
            ? Icon(Icons.check, size: 14, color: scheme.onPrimary)
            : null,
      ),
    );
  }
}
