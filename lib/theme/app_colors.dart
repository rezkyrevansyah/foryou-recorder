import 'package:flutter/painting.dart';

/// Token warna dari variabel Figma (DESIGN.md Bagian 3). Jangan tulis hex di widget.
abstract final class AppColors {
  // Redesain minimalis. Satu aksen hijau yang juga menandai status siap.
  static const kanvas = Color(0xFFFAFAF8);
  static const permukaan = Color(0xFFFFFFFF);
  static const permukaanRedup = Color(0xFFF3F3F0);
  static const garis = Color(0xFFE7E7E2);
  static const garisKuat = Color(0xFFCFCFC8);
  static const tinta = Color(0xFF141414);
  static const teks = Color(0xFF171717);
  static const teksKedua = Color(0xFF66665F);
  static const teksRedup = Color(0xFFA3A39C);
  static const hijau = Color(0xFF16A34A);
  static const hijauLembut = Color(0xFFE6F5EB);
  static const hijauTeks = Color(0xFF0D7A35);
  static const kuning = Color(0xFFD97706);
  static const kuningLembut = Color(0xFFFDF1DC);
  static const kuningTeks = Color(0xFF8F4B00);
  static const merah = Color(0xFFDC2626);
  static const merahLembut = Color(0xFFFCE9E9);
  static const merahTeks = Color(0xFF9F1B1B);
  static const hitamVideo = Color(0xFF0B0B0B);
  static const putihVideo = Color(0xFFF5F5F2);

  // Token lama (Material 3), dihapus setelah semua layar pindah.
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
