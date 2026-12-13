import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'tekan.dart';

/// Tombol utama Beranda: lingkaran besar dengan titik merah dan label di bawahnya.
class TombolRekam extends StatelessWidget {
  const TombolRekam({super.key, required this.label, required this.onTap});

  final String label;

  /// Null membuat tombol nonaktif.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final aktif = onTap != null;
    return Tekan(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s12,
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: aktif ? AppColors.tinta : AppColors.permukaanRedup,
            ),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: aktif ? AppColors.merah : AppColors.garisKuat,
              ),
            ),
          ),
          Text(
            label,
            style: AppText.tombol.copyWith(
              color: aktif ? AppColors.teks : AppColors.teksRedup,
            ),
          ),
        ],
      ),
    );
  }
}
