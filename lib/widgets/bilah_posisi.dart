import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// Bilah posisi video: jalur tipis dengan titik putih yang bisa diketuk dan digeser.
class BilahPosisi extends StatelessWidget {
  const BilahPosisi({
    super.key,
    required this.nilai,
    required this.label,
    required this.teksNilai,
    required this.onUbah,
    required this.onSelesai,
    this.aktif = true,
  });

  /// 0 sampai 1.
  final double nilai;
  final String label;
  final String teksNilai;
  final bool aktif;
  final ValueChanged<double> onUbah;
  final ValueChanged<double> onSelesai;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      value: teksNilai,
      slider: true,
      enabled: aktif,
      child: LayoutBuilder(
        builder: (context, batas) {
          final lebar = batas.maxWidth;
          double ke(double dx) => (dx / lebar).clamp(0.0, 1.0);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: aktif ? (d) => onSelesai(ke(d.localPosition.dx)) : null,
            onHorizontalDragUpdate: aktif
                ? (d) => onUbah(ke(d.localPosition.dx))
                : null,
            onHorizontalDragEnd: aktif ? (_) => onSelesai(nilai) : null,
            child: SizedBox(
              height: 32,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.teksKedua,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    height: 4,
                    width: lebar * nilai.clamp(0.0, 1.0),
                    decoration: BoxDecoration(
                      color: AppColors.putihVideo,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Positioned(
                    left: (lebar * nilai.clamp(0.0, 1.0) - 6).clamp(
                      0.0,
                      lebar - 12,
                    ),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: AppColors.putihVideo,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
