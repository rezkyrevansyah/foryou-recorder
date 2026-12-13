import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Ikon di dalam kotak kecil. Terpilih memakai latar tinta dan ikon putih.
class KotakIkon extends StatelessWidget {
  const KotakIkon({
    super.key,
    required this.ikon,
    this.terpilih = false,
    this.redup = false,
  });

  final IconData ikon;
  final bool terpilih;
  final bool redup;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Opacity(
        opacity: redup ? 0.45 : 1,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: terpilih ? AppColors.tinta : AppColors.permukaanRedup,
            borderRadius: AppRadius.circular(AppRadius.r12),
          ),
          child: Icon(
            ikon,
            size: 18,
            color: terpilih ? AppColors.permukaan : AppColors.teksKedua,
          ),
        ),
      ),
    );
  }
}
