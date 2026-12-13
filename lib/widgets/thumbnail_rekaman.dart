import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../models/rekaman.dart';
import '../recorder/rekaman_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_tokens.dart';

/// Gambar mini 48x56 untuk item rekaman. Rekaman rusak memakai ikon peringatan.
class ThumbnailRekaman extends StatelessWidget {
  const ThumbnailRekaman({
    super.key,
    required this.rekaman,
    required this.repo,
  });

  final Rekaman rekaman;
  final PenyediaGambarMini repo;

  static const lebar = 48.0;
  static const tinggi = 56.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.circular(AppRadius.r12),
        child: SizedBox(
          width: lebar,
          height: tinggi,
          child: rekaman.rusak
              ? const ColoredBox(
                  color: AppColors.merahLembut,
                  child: Icon(
                    AppIkon.peringatan,
                    size: 20,
                    color: AppColors.merahTeks,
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
                    return const ColoredBox(
                      color: AppColors.hitamVideo,
                      child: Icon(
                        AppIkon.film,
                        size: 20,
                        color: AppColors.putihVideo,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
