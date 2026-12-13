import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'kotak_ikon.dart';
import 'tekan.dart';

/// Baris pilihan tunggal: terpilih, biasa, atau nonaktif. Dipakai di dalam `GrupBaris`.
/// Seluruh baris dapat diketuk dan dibaca pembaca layar sebagai satu pilihan.
class PilihanRadio extends StatelessWidget {
  const PilihanRadio({
    super.key,
    required this.judul,
    required this.keterangan,
    required this.terpilih,
    required this.onTap,
    this.ikon,
  });

  final String judul;
  final String keterangan;
  final bool terpilih;
  final IconData? ikon;

  /// Null membuat baris nonaktif.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final aktif = onTap != null;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: terpilih,
      enabled: aktif,
      button: true,
      onTap: onTap,
      child: Tekan(
        onTap: onTap,
        semanticsAktif: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              if (ikon != null)
                KotakIkon(ikon: ikon!, terpilih: terpilih, redup: !aktif),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: AppText.label.copyWith(
                        color: aktif ? AppColors.teks : AppColors.teksKedua,
                      ),
                    ),
                    Text(keterangan, style: AppText.kecil),
                  ],
                ),
              ),
              Opacity(
                opacity: aktif ? 1 : 0.45,
                child: _Radio(terpilih: terpilih),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.terpilih});

  final bool terpilih;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedContainer(
        key: terpilih ? const ValueKey('terpilih') : null,
        duration: const Duration(milliseconds: 140),
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: terpilih ? AppColors.tinta : AppColors.garisKuat,
            width: terpilih ? 6.5 : 1.5,
          ),
        ),
      ),
    );
  }
}
