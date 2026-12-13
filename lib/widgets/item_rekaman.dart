import 'package:flutter/material.dart';

import '../l10n/konteks.dart';
import '../models/rekaman.dart';
import '../recorder/rekaman_repository.dart';
import '../theme/app_tokens.dart';
import '../util/format_rekaman.dart';
import 'thumbnail_rekaman.dart';

/// Satu baris di daftar Hasil Rekaman (Figma: "Item rekaman").
class ItemRekaman extends StatelessWidget {
  const ItemRekaman({
    super.key,
    required this.rekaman,
    required this.repo,
    required this.onTap,
  });

  final Rekaman rekaman;
  final PenyediaGambarMini repo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final redup = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final ringkas =
        '${FormatRekaman.durasi(rekaman.durasi, tidakDiketahui: context.t.tidakDiketahui)} · ${FormatRekaman.ukuran(rekaman.ukuranBytes, bahasa: context.kodeBahasa)}';
    return Semantics(
      button: true,
      label:
          '${rekaman.nama}, ${FormatRekaman.tanggalJam(rekaman.waktu, bahasa: context.kodeBahasa)}, $ringkas'
          '${rekaman.rusak ? ', ${context.t.rusak}' : ''}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.circular(AppRadius.r16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                ThumbnailRekaman(rekaman: rekaman, repo: repo),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s4,
                    children: [
                      Text(
                        rekaman.nama,
                        style: text.labelLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        FormatRekaman.tanggalJam(
                          rekaman.waktu,
                          bahasa: context.kodeBahasa,
                        ),
                        style: redup,
                      ),
                      Wrap(
                        spacing: AppSpacing.s8,
                        children: [
                          Text(ringkas, style: redup),
                          if (rekaman.rusak)
                            Text(
                              context.t.rusak,
                              style: text.labelSmall?.copyWith(
                                color: scheme.error,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: scheme.onSurfaceVariant,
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
