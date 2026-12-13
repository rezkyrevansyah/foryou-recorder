import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Kartu keadaan kosong, galat, atau tidak ditemukan: ikon, judul, pesan, dan satu jalan kembali (TB-12).
class KartuKeadaan extends StatelessWidget {
  const KartuKeadaan({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
  });

  final IconData ikon;
  final String judul;
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s32,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.circular(AppRadius.r28),
      ),
      child: Column(
        spacing: AppSpacing.s12,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Icon(ikon, size: 24, color: scheme.primary),
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              judul,
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
          ),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (labelAksi != null)
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: onAksi,
              child: Text(labelAksi!),
            ),
        ],
      ),
    );
  }
}
