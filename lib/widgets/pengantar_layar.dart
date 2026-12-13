import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// Eyebrow, judul besar, dan keterangan di atas layar.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s4,
      children: [
        Text(
          eyebrow,
          style: AppText.labelKecil.copyWith(
            color: AppColors.hijauTeks,
            fontWeight: FontWeight.w600,
          ),
        ),
        Semantics(
          header: true,
          child: Text(judul, style: AppText.judulHalaman),
        ),
        if (keterangan != null) Text(keterangan!, style: AppText.isi),
      ],
    );
  }
}
