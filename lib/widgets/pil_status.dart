import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'titik_status.dart';

enum NadaStatus { siap, peringatan, merekam, dijeda }

/// Penanda status satu baris selebar teksnya: titik berwarna dan teks pendek.
class PilStatus extends StatelessWidget {
  const PilStatus({super.key, required this.nada, required this.teks});

  final NadaStatus nada;
  final String teks;

  @override
  Widget build(BuildContext context) {
    final (warna, latar, isi) = switch (nada) {
      NadaStatus.siap => (
        AppColors.hijau,
        AppColors.hijauLembut,
        AppColors.hijauTeks,
      ),
      NadaStatus.peringatan => (
        AppColors.kuning,
        AppColors.kuningLembut,
        AppColors.kuningTeks,
      ),
      NadaStatus.merekam => (
        AppColors.merah,
        AppColors.merahLembut,
        AppColors.merahTeks,
      ),
      NadaStatus.dijeda => (
        AppColors.teksRedup,
        AppColors.permukaanRedup,
        AppColors.teksKedua,
      ),
    };
    return Semantics(
      liveRegion: true,
      label: teks,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.only(
          left: AppSpacing.s8,
          right: AppSpacing.s12,
          top: AppSpacing.s4,
          bottom: AppSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: latar,
          borderRadius: AppRadius.circular(AppRadius.penuh),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TitikStatus(
              warna: warna,
              berkedip: nada == NadaStatus.siap || nada == NadaStatus.merekam,
            ),
            const SizedBox(width: AppSpacing.s4),
            Flexible(
              child: Text(
                teks,
                style: AppText.label.copyWith(color: isi, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
