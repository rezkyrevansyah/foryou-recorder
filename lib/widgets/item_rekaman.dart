import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../models/rekaman.dart';
import '../recorder/rekaman_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../util/format_rekaman.dart';
import 'tekan.dart';
import 'thumbnail_rekaman.dart';

/// Satu baris di daftar Hasil Rekaman.
class ItemRekaman extends StatelessWidget {
  const ItemRekaman({
    super.key,
    required this.rekaman,
    required this.repo,
    required this.onTap,
  });

  final Rekaman rekaman;
  final PenyediaGambarMini repo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ringkas =
        '${FormatRekaman.durasi(rekaman.durasi, tidakDiketahui: context.t.tidakDiketahui)} · ${FormatRekaman.ukuran(rekaman.ukuranBytes, bahasa: context.kodeBahasa)}';
    final tanggal = FormatRekaman.tanggalJam(
      rekaman.waktu,
      bahasa: context.kodeBahasa,
    );
    return Semantics(
      button: true,
      label:
          '${rekaman.nama}, $tanggal, $ringkas'
          '${rekaman.rusak ? ', ${context.t.rusak}' : ''}',
      excludeSemantics: true,
      onTap: onTap,
      child: Tekan(
        onTap: onTap,
        semanticsAktif: false,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s12),
          decoration: BoxDecoration(
            color: AppColors.permukaan,
            borderRadius: AppRadius.circular(AppRadius.r16),
            border: Border.all(color: AppColors.garis),
          ),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              ThumbnailRekaman(rekaman: rekaman, repo: repo),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      rekaman.nama,
                      style: AppText.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(tanggal, style: AppText.kecil),
                    Wrap(
                      spacing: AppSpacing.s8,
                      children: [
                        Text(ringkas, style: AppText.kecil),
                        if (rekaman.rusak)
                          Text(
                            context.t.rusak,
                            style: AppText.labelKecil.copyWith(
                              color: AppColors.merahTeks,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const ExcludeSemantics(
                child: Icon(
                  AppIkon.panahKanan,
                  size: 18,
                  color: AppColors.teksRedup,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
