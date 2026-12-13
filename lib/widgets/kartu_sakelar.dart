import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'tekan.dart';

/// Baris dengan sakelar hidup/mati. Dipakai di dalam `GrupBaris`.
/// Seluruh baris dapat diketuk dan dibaca pembaca layar sebagai satu sakelar.
class KartuSakelar extends StatelessWidget {
  const KartuSakelar({
    super.key,
    required this.judul,
    required this.keterangan,
    required this.nilai,
    required this.onUbah,
  });

  final String judul;
  final String keterangan;
  final bool nilai;
  final ValueChanged<bool> onUbah;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        toggled: nilai,
        button: true,
        onTap: () => onUbah(!nilai),
        child: Tekan(
          onTap: () => onUbah(!nilai),
          semanticsAktif: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              spacing: AppSpacing.s16,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(judul, style: AppText.label),
                      Text(keterangan, style: AppText.kecil),
                    ],
                  ),
                ),
                ExcludeSemantics(child: Sakelar(nilai: nilai)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sakelar bergeser: hijau saat hidup, abu-abu saat mati. Tampilan saja, ketukan diurus pembungkus.
class Sakelar extends StatelessWidget {
  const Sakelar({super.key, required this.nilai});

  final bool nilai;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      width: 48,
      height: 28,
      padding: const EdgeInsets.all(3),
      alignment: nilai ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: nilai ? AppColors.hijau : AppColors.garisKuat,
        borderRadius: AppRadius.circular(AppRadius.penuh),
      ),
      child: Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: AppColors.permukaan,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
