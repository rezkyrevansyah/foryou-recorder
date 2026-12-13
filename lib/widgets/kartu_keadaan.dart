import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'tombol.dart';

/// Keadaan kosong, galat, atau tidak ditemukan: ikon, judul, pesan, dan satu jalan kembali (TB-12).
class KartuKeadaan extends StatelessWidget {
  const KartuKeadaan({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
  });

  final IconData ikon;
  final String judul;
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s32),
      child: Column(
        spacing: AppSpacing.s12,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.permukaanRedup,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Icon(ikon, size: 24, color: AppColors.teksKedua),
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              judul,
              textAlign: TextAlign.center,
              style: AppText.judul,
            ),
          ),
          Text(pesan, textAlign: TextAlign.center, style: AppText.isi),
          if (labelAksi != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Tombol(label: labelAksi!, onPressed: onAksi),
          ],
        ],
      ),
    );
  }
}
