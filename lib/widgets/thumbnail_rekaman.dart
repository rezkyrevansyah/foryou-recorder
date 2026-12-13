import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/rekaman.dart';
import '../recorder/rekaman_repository.dart';
import '../theme/app_tokens.dart';

/// Gambar mini 52x56 untuk item rekaman. Rekaman rusak memakai ikon peringatan (Figma: "Thumbnail").
class ThumbnailRekaman extends StatelessWidget {
  const ThumbnailRekaman({
    super.key,
    required this.rekaman,
    required this.repo,
  });

  final Rekaman rekaman;
  final PenyediaGambarMini repo;

  static const lebar = 52.0;
  static const tinggi = 56.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.circular(AppRadius.r12),
        child: SizedBox(
          width: lebar,
          height: tinggi,
          child: rekaman.rusak
              ? ColoredBox(
                  color: scheme.errorContainer,
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 24,
                    color: scheme.error,
                  ),
                )
              : FutureBuilder<Uint8List?>(
                  future: repo.gambarMini(rekaman.id),
                  builder: (context, snap) {
                    final data = snap.data;
                    if (data != null) {
                      return Image.memory(
                        data,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      );
                    }
                    return ColoredBox(
                      color: scheme.inverseSurface,
                      child: Icon(
                        Icons.videocam_outlined,
                        size: 24,
                        color: scheme.onInverseSurface,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
