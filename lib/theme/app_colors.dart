import 'package:flutter/painting.dart';

/// Token warna dari variabel Figma (DESIGN.md Bagian 3). Jangan tulis hex di widget.
abstract final class AppColors {
  // Permukaan dan teks
  static const surfaceCanvas = Color(0xFFFFFBFE);
  static const surfaceCard = Color(0xFFF7F2FA);
  static const surfaceRaised = Color(0xFFF3EDF7);
  static const surfaceHigh = Color(0xFFECE6F0);
  static const surfaceInverse = Color(0xFF313033);
  static const textPrimary = Color(0xFF1D1B20);
  static const textSecondary = Color(0xFF49454F);
  static const textInverse = Color(0xFFF5EFF7);
  static const borderSubtle = Color(0xFFCAC4D0);
  static const borderStrong = Color(0xFF79747E);

  // Aksen
  static const accentPrimary = Color(0xFF6750A4);
  static const accentOnPrimary = Color(0xFFFFFFFF);
  static const accentContainer = Color(0xFFEADDFF);
  static const accentOnContainer = Color(0xFF21005D);

  // Galat
  static const feedbackError = Color(0xFFB3261E);
  static const feedbackOnError = Color(0xFFFFFFFF);
  static const feedbackErrorContainer = Color(0xFFF9DEDC);
  static const feedbackOnErrorContainer = Color(0xFF410E0B);

  // Nonaktif
  static const stateDisabledSurface = Color(0xFFE9E3EA);
  static const stateDisabledText = Color(0xFF625D67);

  // Hanya mengisi peran wajib ColorScheme, tidak dipakai di layar (baseline Material 3)
  static const unusedSecondary = Color(0xFF625B71);
  static const unusedOnSecondary = Color(0xFFFFFFFF);
}
