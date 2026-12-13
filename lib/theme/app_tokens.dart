import 'package:flutter/painting.dart';

/// Skala jarak dari Figma (token spacing/*).
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
}

/// Skala sudut dari Figma (token radius/*).
abstract final class AppRadius {
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r24 = 24;
  static const double r28 = 28;

  static const double penuh = 999;

  static BorderRadius circular(double r) => BorderRadius.circular(r);
}

/// Ukuran tombol yang lebih kecil dari bawaan tema (tinggi 48), untuk dialog dan baris tombol sekunder.
abstract final class AppSizes {
  static const Size tombolKecil = Size(0, 40);
  static const Size tombolDialog = Size(64, 40);
}
