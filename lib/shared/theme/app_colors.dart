import 'package:flutter/material.dart';

/// Paleta de cores do app, com variação light/dark.
///
/// Uso dentro dos widgets:
/// ```dart
/// final colors = AppColors.of(context);
/// Container(color: colors.surface);
/// ```
class AppColors {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryFacet,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.border,
    required this.focus,
    required this.success,
    required this.warning,
    required this.error,
    required this.onError,
    required this.scrim,
    required this.loose,
    required this.onLoose,
    required this.looseFacet,
    required this.ghost,
    required this.ghostFacet,
    required this.ghostAlt,
    required this.ghostAltFacet,
    required this.skeleton,
    required this.skeletonHighlight,
    required this.logoTable,
    required this.logoTopLeft,
    required this.logoTopRight,
    required this.logoLeft,
    required this.logoRight,
  });

  /// Cor principal (botões, destaques).
  final Color primary;

  /// Texto/ícone sobre [primary].
  final Color onPrimary;

  final Color secondary;
  final Color onSecondary;

  /// Faceta de luz desenhada sobre [secondary] (cabeçalhos lapidados).
  final Color secondaryFacet;

  /// Fundo da tela.
  final Color background;

  /// Fundo de cards, campos, superfícies elevadas.
  final Color surface;

  final Color textPrimary;
  final Color textSecondary;

  /// Texto de exemplo dentro de campos vazios.
  final Color textHint;

  /// Bordas e divisores.
  final Color border;

  /// Contorno do campo em foco.
  final Color focus;

  final Color success;
  final Color warning;
  final Color error;

  /// Texto sobre [error].
  final Color onError;

  /// Véu atrás de diálogos.
  final Color scrim;

  // Itens sem categoria, que só existem em coleções.
  final Color loose;
  final Color onLoose;
  final Color looseFacet;

  // Faixas apagadas que preenchem telas vazias.
  final Color ghost;
  final Color ghostFacet;
  final Color ghostAlt;
  final Color ghostAltFacet;

  /// Lugar dos textos enquanto uma lista carrega, e o brilho que passa por ele.
  final Color skeleton;
  final Color skeletonHighlight;

  // Facetas da pedra da marca (ver `AppLogo`).
  final Color logoTable;
  final Color logoTopLeft;
  final Color logoTopRight;
  final Color logoLeft;
  final Color logoRight;

  /// Retorna a paleta certa conforme o tema ativo (light ou dark).
  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  // --- Paleta LIGHT ---
  static const AppColors light = AppColors(
    primary: Color(0xFF14606D),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF7ED5D8),
    onSecondary: Color(0xFF0B3F49),
    secondaryFacet: Color(0xFF8BD9DC),
    background: Color(0xFFE6F5F4),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0B3F49),
    textSecondary: Color(0xFF3A656F),
    textHint: Color(0xFF4F747D),
    border: Color(0xFF8DBDC3),
    focus: Color(0xFF2799A6),
    success: Color(0xFF1C7A59),
    warning: Color(0xFF8A5700),
    error: Color(0xFFB8364C),
    onError: Color(0xFFFFFFFF),
    scrim: Color(0x8C0B3F49),
    loose: Color(0xFF14606D),
    onLoose: Color(0xFFDDF4F4),
    looseFacet: Color(0xFF135A67),
    ghost: Color(0xFFD3ECEC),
    ghostFacet: Color(0xFFE2F3F3),
    ghostAlt: Color(0xFFDDF1F0),
    ghostAltFacet: Color(0xFFE9F6F5),
    skeleton: Color(0xFFB4D8DA),
    skeletonHighlight: Color(0xFFF3FBFB),
    logoTable: Color(0xFF7ED5D8),
    logoTopLeft: Color(0xFF55BCC4),
    logoTopRight: Color(0xFF3BA9B4),
    logoLeft: Color(0xFF43B0BA),
    logoRight: Color(0xFF2996A3),
  );

  // --- Paleta DARK (proposta, ainda sem telas desenhadas) ---
  static const AppColors dark = AppColors(
    primary: Color(0xFF7ED5D8),
    onPrimary: Color(0xFF0B3F49),
    secondary: Color(0xFF14606D),
    onSecondary: Color(0xFFDDF4F4),
    secondaryFacet: Color(0xFF1D6C79),
    background: Color(0xFF062329),
    surface: Color(0xFF0E343C),
    textPrimary: Color(0xFFE6F5F4),
    textSecondary: Color(0xFFA3C7CB),
    textHint: Color(0xFF8FB3B8),
    border: Color(0xFF3F737C),
    focus: Color(0xFF62C5CB),
    success: Color(0xFF6FCBA3),
    warning: Color(0xFFF3B643),
    error: Color(0xFFF58A9A),
    onError: Color(0xFF4D0F1B),
    scrim: Color(0xB3021216),
    loose: Color(0xFF14606D),
    onLoose: Color(0xFFDDF4F4),
    looseFacet: Color(0xFF1D6C79),
    ghost: Color(0xFF08282F),
    ghostFacet: Color(0xFF0A2C33),
    ghostAlt: Color(0xFF07252B),
    ghostAltFacet: Color(0xFF08292F),
    skeleton: Color(0xFF14434C),
    skeletonHighlight: Color(0xFF3B7680),
    logoTable: Color(0xFF7ED5D8),
    logoTopLeft: Color(0xFF55BCC4),
    logoTopRight: Color(0xFF3BA9B4),
    logoLeft: Color(0xFF43B0BA),
    logoRight: Color(0xFF2996A3),
  );
}
