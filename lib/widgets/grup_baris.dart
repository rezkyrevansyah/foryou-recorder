import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Kelompok baris dalam satu kotak bergaris tipis, dipisah garis halus.
class GrupBaris extends StatelessWidget {
  const GrupBaris({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.permukaan,
        borderRadius: AppRadius.circular(AppRadius.r16),
        border: Border.all(color: AppColors.garis),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const _Pemisah(),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Pemisah extends StatelessWidget {
  const _Pemisah();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: AppSpacing.s16),
    child: SizedBox(height: 1, child: ColoredBox(color: AppColors.garis)),
  );
}
