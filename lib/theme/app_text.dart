import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Gaya teks. Satu keluarga font (Inter, dibundel) dengan tiga bobot: 400, 500, dan 600.
abstract final class AppText {
  static const _keluarga = 'Inter';

  static const judulHalaman = TextStyle(
    fontFamily: _keluarga,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
    color: AppColors.teks,
  );

  static const judul = TextStyle(
    fontFamily: _keluarga,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: AppColors.teks,
  );

  static const sub = TextStyle(
    fontFamily: _keluarga,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    color: AppColors.teks,
  );

  static const isi = TextStyle(
    fontFamily: _keluarga,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    color: AppColors.teksKedua,
  );

  static const kecil = TextStyle(
    fontFamily: _keluarga,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.teksKedua,
  );

  static const label = TextStyle(
    fontFamily: _keluarga,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w500,
    color: AppColors.teks,
  );

  static const labelKecil = TextStyle(
    fontFamily: _keluarga,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: AppColors.teksKedua,
  );

  static const tombol = TextStyle(
    fontFamily: _keluarga,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );

  static const pewaktu = TextStyle(
    fontFamily: _keluarga,
    fontSize: 64,
    height: 72 / 64,
    fontWeight: FontWeight.w500,
    letterSpacing: -2,
    color: AppColors.teks,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
