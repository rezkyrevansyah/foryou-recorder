import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'tombol.dart';

/// Dialog konfirmasi dengan dua tombol. Mengembalikan true bila pengguna menyetujui.
Future<bool?> tampilDialogKonfirmasi(
  BuildContext context, {
  required IconData ikon,
  required String judul,
  required String isi,
  required String labelBatal,
  required String labelSetuju,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: labelBatal,
    barrierColor: const Color(0x66000000),
    transitionDuration: const Duration(milliseconds: 160),
    transitionBuilder: (context, animasi, _, anak) => FadeTransition(
      opacity: animasi,
      child: ScaleTransition(
        scale: Tween(
          begin: 0.96,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animasi, curve: Curves.easeOut)),
        child: anak,
      ),
    ),
    pageBuilder: (context, _, _) => DialogKonfirmasi(
      ikon: ikon,
      judul: judul,
      isi: isi,
      labelBatal: labelBatal,
      labelSetuju: labelSetuju,
    ),
  );
}

class DialogKonfirmasi extends StatelessWidget {
  const DialogKonfirmasi({
    super.key,
    required this.ikon,
    required this.judul,
    required this.isi,
    required this.labelBatal,
    required this.labelSetuju,
  });

  final IconData ikon;
  final String judul;
  final String isi;
  final String labelBatal;
  final String labelSetuju;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          namesRoute: true,
          label: judul,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            margin: const EdgeInsets.all(AppSpacing.s24),
            padding: const EdgeInsets.all(AppSpacing.s24),
            decoration: BoxDecoration(
              color: AppColors.permukaan,
              borderRadius: AppRadius.circular(AppRadius.r24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.merahLembut,
                    shape: BoxShape.circle,
                  ),
                  child: ExcludeSemantics(
                    child: Icon(ikon, size: 20, color: AppColors.merahTeks),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(judul, style: AppText.judul),
                const SizedBox(height: AppSpacing.s8),
                Text(isi, style: AppText.isi),
                const SizedBox(height: AppSpacing.s24),
                Row(
                  spacing: AppSpacing.s12,
                  children: [
                    Expanded(
                      child: Tombol(
                        label: labelBatal,
                        gaya: GayaTombol.garis,
                        tinggi: 48,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    Expanded(
                      child: Tombol(
                        label: labelSetuju,
                        gaya: GayaTombol.bahaya,
                        tinggi: 48,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
