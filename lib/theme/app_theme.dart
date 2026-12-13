import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema dasar untuk rangka Material (navigasi, rute, dan teks bawaan). Tampilan komponen
/// digambar sendiri dari token di `app_colors.dart`, `app_text.dart`, dan `app_tokens.dart`.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.tinta,
      brightness: Brightness.light,
      surface: AppColors.kanvas,
    ),
    scaffoldBackgroundColor: AppColors.kanvas,
    canvasColor: AppColors.kanvas,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: Typography.blackMountainView.apply(
      fontFamily: 'Inter',
      bodyColor: AppColors.teks,
      displayColor: AppColors.teks,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
