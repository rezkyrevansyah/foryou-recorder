import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'tekan.dart';

enum GayaTombol { utama, garis, bahaya, bahayaLembut, teks }

/// Tombol datar berbentuk kapsul. Menggantikan FilledButton, OutlinedButton, dan TextButton.
class Tombol extends StatelessWidget {
  const Tombol({
    super.key,
    required this.label,
    required this.onPressed,
    this.gaya = GayaTombol.utama,
    this.ikon,
    this.tinggi = 52,
  });

  final String label;

  /// Null membuat tombol nonaktif.
  final VoidCallback? onPressed;
  final GayaTombol gaya;
  final IconData? ikon;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    final aktif = onPressed != null;
    final (latar, isi, tepi) = switch ((aktif, gaya)) {
      (false, GayaTombol.garis) => (null, AppColors.teksRedup, AppColors.garis),
      (false, GayaTombol.teks) => (null, AppColors.teksRedup, null),
      (false, _) => (AppColors.permukaanRedup, AppColors.teksRedup, null),
      (_, GayaTombol.utama) => (AppColors.tinta, AppColors.permukaan, null),
      (_, GayaTombol.bahaya) => (AppColors.merah, AppColors.permukaan, null),
      (_, GayaTombol.bahayaLembut) => (
        AppColors.merahLembut,
        AppColors.merahTeks,
        null,
      ),
      (_, GayaTombol.garis) => (null, AppColors.teks, AppColors.garisKuat),
      (_, GayaTombol.teks) => (null, AppColors.teks, null),
    };
    return Tekan(
      onTap: onPressed,
      child: Container(
        height: tinggi,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: latar,
          borderRadius: AppRadius.circular(AppRadius.penuh),
          border: tepi == null ? null : Border.all(color: tepi),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s8,
          children: [
            if (ikon != null)
              ExcludeSemantics(child: Icon(ikon, size: 18, color: isi)),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.tombol.copyWith(color: isi),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
