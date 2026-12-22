import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Textos do app. Red Hat Display nos títulos, Red Hat Text no resto.
///
/// Uso: `Theme.of(context).textTheme.displayMedium`.
class AppTypography {
  const AppTypography._();

  static const String displayFamily = 'Red Hat Display';
  static const String textFamily = 'Red Hat Text';

  static TextTheme textTheme(AppColors c) {
    return TextTheme(
      // Nome do app na tela de entrar.
      displayLarge: _display(66, -1.7, c.primary),
      // Título de cabeçalho.
      displayMedium: _display(52, -1.4, c.textPrimary),
      // Título das áreas do app.
      displaySmall: _display(42, -1.1, c.primary),
      // Prévia da categoria no formulário.
      headlineLarge: _display(38, -1, c.textPrimary, height: 1.12),
      // Nome da categoria na faixa.
      headlineMedium: _display(32, -.9, c.textPrimary, height: 1.05),
      // Título de formulários e diálogos.
      headlineSmall: _display(28, -.7, c.primary, height: 1.1),
      // Frase de apoio em destaque.
      titleLarge: _text(19, FontWeight.w400, 1.45, c.textPrimary),
      // Subtítulo de cabeçalho.
      titleMedium: _text(17, FontWeight.w500, 1.4, c.textPrimary),
      // Texto secundário das faixas e rótulo de seções.
      titleSmall: _text(15, FontWeight.w500, 1.3, c.textPrimary),
      // Texto digitado em campos.
      bodyLarge: _text(18, FontWeight.w500, 1.3, c.textPrimary),
      // Texto corrido.
      bodyMedium: _text(16, FontWeight.w400, 1.45, c.textSecondary),
      // Mensagens de erro e apoio dos campos.
      bodySmall: _text(14, FontWeight.w400, 1.3, c.textSecondary),
      // Botões.
      labelLarge: _text(17, FontWeight.w600, 1.3, c.textPrimary),
      // Links em texto.
      labelMedium: _text(16, FontWeight.w500, 1.4, c.primary),
      // Rótulo de campos.
      labelSmall: _text(14, FontWeight.w500, 1.3, c.textSecondary),
    );
  }

  static TextStyle _display(
    double size,
    double spacing,
    Color color, {
    double height = 1.02,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontWeight: FontWeight.w800,
      fontSize: size,
      height: height,
      letterSpacing: spacing,
      leadingDistribution: TextLeadingDistribution.even,
      color: color,
    );
  }

  static TextStyle _text(
    double size,
    FontWeight weight,
    double height,
    Color color,
  ) {
    return TextStyle(
      fontFamily: textFamily,
      fontWeight: weight,
      fontSize: size,
      height: height,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
      color: color,
    );
  }
}
