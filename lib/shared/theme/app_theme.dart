import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_page_transitions.dart';
import 'app_typography.dart';

/// Monta o [ThemeData] do app a partir de uma [AppColors].
///
/// No `MaterialApp`:
/// ```dart
/// MaterialApp(
///   theme: AppTheme.light,
///   darkTheme: AppTheme.dark,
///   themeMode: ThemeMode.system,
/// );
/// ```
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(Brightness.light, AppColors.light);
  static ThemeData get dark => _build(Brightness.dark, AppColors.dark);

  /// Barras do sistema transparentes, com ícones que contrastam com o fundo.
  static SystemUiOverlayStyle systemOverlay(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final icons = isDark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarIconBrightness: icons,
    );
  }

  static ThemeData _build(Brightness brightness, AppColors c) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      surface: c.surface,
      onSurface: c.textPrimary,
      error: c.error,
      onError: c.onError,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      dividerColor: c.border,
      fontFamily: AppTypography.textFamily,
      textTheme: AppTypography.textTheme(c),
      // No tamanho padrão, a data por extenso não cabe.
      datePickerTheme: DatePickerThemeData(
        headerHeadlineStyle: AppTypography.textTheme(
          c,
        ).headlineSmall!.copyWith(fontSize: 21),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: AppPageTransitions()},
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
