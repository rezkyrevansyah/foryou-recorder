import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'tekan.dart';

/// Bilah judul untuk layar yang dibuka di atas tab: tombol kembali dan judul.
class HeaderLayar extends StatelessWidget {
  const HeaderLayar({super.key, required this.judul, required this.onKembali});

  final String judul;
  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s8,
        AppSpacing.s8,
        AppSpacing.s20,
        AppSpacing.s4,
      ),
      child: Row(
        children: [
          Tekan(
            key: const ValueKey('kembali'),
            onTap: onKembali,
            semanticsLabel: context.t.kembali,
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(AppIkon.panahKiri, size: 22, color: AppColors.teks),
            ),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                judul,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.sub,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
