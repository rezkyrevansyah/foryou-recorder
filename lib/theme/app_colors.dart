import 'package:flutter/painting.dart';

/// Token warna (DESIGN.md Bagian 3). Satu tema terang dengan satu aksen hijau.
/// Jangan tulis hex di widget.
abstract final class AppColors {
  // Permukaan
  static const kanvas = Color(0xFFFAFAF8);
  static const permukaan = Color(0xFFFFFFFF);
  static const permukaanRedup = Color(0xFFF3F3F0);

  // Garis
  static const garis = Color(0xFFE7E7E2);
  static const garisKuat = Color(0xFFCFCFC8);

  // Teks dan tinta
  static const tinta = Color(0xFF141414);
  static const teks = Color(0xFF171717);
  static const teksKedua = Color(0xFF66665F);
  static const teksRedup = Color(0xFFA3A39C);

  // Hijau: aksen, status siap, dan sakelar hidup
  static const hijau = Color(0xFF16A34A);
  static const hijauLembut = Color(0xFFE6F5EB);
  static const hijauTeks = Color(0xFF0D7A35);

  // Kuning: peringatan dan rekaman belum disimpan
  static const kuning = Color(0xFFD97706);
  static const kuningLembut = Color(0xFFFDF1DC);
  static const kuningTeks = Color(0xFF8F4B00);

  // Merah: merekam, galat, dan tindakan menghapus
  static const merah = Color(0xFFDC2626);
  static const merahLembut = Color(0xFFFCE9E9);
  static const merahTeks = Color(0xFF9F1B1B);

  // Pemutar video
  static const hitamVideo = Color(0xFF0B0B0B);
  static const putihVideo = Color(0xFFF5F5F2);
}
