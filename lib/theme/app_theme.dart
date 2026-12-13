import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Warna yang tidak punya peran di ColorScheme: status rekaman dan kontrol nonaktif.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.disabledSurface,
    required this.disabledText,
    required this.recording,
    required this.onRecording,
    required this.paused,
    required this.onPaused,
    required this.unsaved,
    required this.onUnsaved,
    required this.damaged,
    required this.onDamaged,
  });

  final Color disabledSurface;
  final Color disabledText;
  final Color recording;
  final Color onRecording;
  final Color paused;
  final Color onPaused;
  final Color unsaved;
  final Color onUnsaved;
  final Color damaged;
  final Color onDamaged;

  static const standard = AppStatusColors(
    disabledSurface: AppColors.stateDisabledSurface,
    disabledText: AppColors.stateDisabledText,
    recording: AppColors.feedbackErrorContainer,
    onRecording: AppColors.feedbackOnErrorContainer,
    // Frame Dijeda di Figma memakai panel accent/container.
    paused: AppColors.accentContainer,
    onPaused: AppColors.accentOnContainer,
    unsaved: AppColors.surfaceHigh,
    onUnsaved: AppColors.textSecondary,
    damaged: AppColors.feedbackErrorContainer,
    onDamaged: AppColors.feedbackError,
  );

  @override
  AppStatusColors copyWith() => this;

  // Tema hanya satu (terang), jadi interpolasi tidak diperlukan.
  @override
  AppStatusColors lerp(ThemeExtension<AppStatusColors>? other, double t) =>
      other is AppStatusColors && t >= 0.5 ? other : this;
}

/// Gaya teks di luar TextTheme.
abstract final class AppTextStyles {
  static const timer = TextStyle(
    fontSize: 56,
    height: 64 / 56,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

abstract final class AppTheme {
  static const _colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.accentPrimary,
    onPrimary: AppColors.accentOnPrimary,
    primaryContainer: AppColors.accentContainer,
    onPrimaryContainer: AppColors.accentOnContainer,
    secondary: AppColors.unusedSecondary,
    onSecondary: AppColors.unusedOnSecondary,
    // NavigationBar membaca indikator dan ikon aktif dari peran secondaryContainer.
    secondaryContainer: AppColors.accentContainer,
    onSecondaryContainer: AppColors.accentOnContainer,
    error: AppColors.feedbackError,
    onError: AppColors.feedbackOnError,
    errorContainer: AppColors.feedbackErrorContainer,
    onErrorContainer: AppColors.feedbackOnErrorContainer,
    surface: AppColors.surfaceCanvas,
    onSurface: AppColors.textPrimary,
    surfaceContainerLowest: AppColors.surfaceCanvas,
    surfaceContainerLow: AppColors.surfaceCard,
    surfaceContainer: AppColors.surfaceRaised,
    surfaceContainerHigh: AppColors.surfaceHigh,
    surfaceContainerHighest: AppColors.surfaceHigh,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.borderStrong,
    outlineVariant: AppColors.borderSubtle,
    inverseSurface: AppColors.surfaceInverse,
    onInverseSurface: AppColors.textInverse,
  );

  // Skala dari Figma (ForYou/*). height = tinggi baris / ukuran font.
  static const _textTheme = TextTheme(
    displayMedium: TextStyle(
      fontSize: 45,
      height: 52 / 45,
      fontWeight: FontWeight.w400,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w400,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w400,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
  );

  static ThemeData get light {
    const status = AppStatusColors.standard;
    const buttonSize = Size.fromHeight(48);
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      scaffoldBackgroundColor: AppColors.surfaceCanvas,
      textTheme: _textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      extensions: const [status],
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surfaceCanvas,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.accentContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
            color: states.contains(WidgetState.selected)
                ? AppColors.accentOnContainer
                : AppColors.textSecondary,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceInverse,
        contentTextStyle: _textTheme.bodyMedium?.copyWith(
          color: AppColors.textInverse,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.circular(AppRadius.r16),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.circular(AppRadius.r28),
        ),
        iconColor: AppColors.textSecondary,
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
        ),
        contentTextStyle: _textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: const StadiumBorder(),
          disabledBackgroundColor: status.disabledSurface,
          disabledForegroundColor: status.disabledText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.borderStrong),
          disabledForegroundColor: status.disabledText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          shape: const StadiumBorder(),
          disabledForegroundColor: status.disabledText,
        ),
      ),
    );
  }
}
