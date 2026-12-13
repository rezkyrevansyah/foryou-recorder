import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// Baris "Rekaman tetap di perangkat ini." di bawah layar perekaman.
class CatatanPrivasi extends StatelessWidget {
  const CatatanPrivasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.s8,
      children: [
        const ExcludeSemantics(
          child: Icon(AppIkon.perisai, size: 14, color: AppColors.teksRedup),
        ),
        Flexible(
          child: Text(
            context.t.catatanPrivasi,
            textAlign: TextAlign.center,
            style: AppText.labelKecil,
          ),
        ),
      ],
    );
  }
}
