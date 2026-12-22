import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Cores que uma categoria pode ter. Cada uma leva o nome de uma pedra.
///
/// São iguais no claro e no escuro: o texto usa sempre [ink], que contrasta com
/// a própria [base].
enum CategoryColor {
  aqua(
    'Água-marinha',
    base: Color(0xFF7ED5D8),
    facet: Color(0xFF8BD9DC),
    ink: Color(0xFF0B3F49),
  ),
  blue(
    'Safira',
    base: Color(0xFF2D5DB0),
    facet: Color(0xFF255296),
    ink: Color(0xFFE3EDFF),
  ),
  indigo(
    'Tanzanita',
    base: Color(0xFF4A4FA8),
    facet: Color(0xFF3F438F),
    ink: Color(0xFFE6E7FF),
  ),
  purple(
    'Ametista',
    base: Color(0xFF74469F),
    facet: Color(0xFF5E4088),
    ink: Color(0xFFF1E4FF),
  ),
  pink(
    'Quartzo-rosa',
    base: Color(0xFFF0A3BF),
    facet: Color(0xFFF2B4CB),
    ink: Color(0xFF4D1029),
  ),
  red(
    'Rubi',
    base: Color(0xFFB5354D),
    facet: Color(0xFFA4344A),
    ink: Color(0xFFFFE3E6),
  ),
  orange(
    'Coral',
    base: Color(0xFFF28C63),
    facet: Color(0xFFF4A17F),
    ink: Color(0xFF47150A),
  ),
  yellow(
    'Âmbar',
    base: Color(0xFFF3B643),
    facet: Color(0xFFF5C365),
    ink: Color(0xFF452C00),
  ),
  lime(
    'Peridoto',
    base: Color(0xFFB4CB5C),
    facet: Color(0xFFC0D478),
    ink: Color(0xFF2C3A05),
  ),
  green(
    'Esmeralda',
    base: Color(0xFF1C7A59),
    facet: Color(0xFF186950),
    ink: Color(0xFFDDF7EA),
  );

  const CategoryColor(
    this.label, {
    required this.base,
    required this.facet,
    required this.ink,
  });

  /// Cor salva com o nome [key]. Se não existir mais, usa a primeira.
  static CategoryColor fromKey(String? key) =>
      values.firstWhere((color) => color.key == key, orElse: () => aqua);

  final String label;

  /// Fundo.
  final Color base;

  /// Faceta de luz ou sombra sobre [base].
  final Color facet;

  /// Texto e ícones sobre [base].
  final Color ink;

  /// Nome salvo nos dados.
  String get key => name;

  /// Texto na matiz desta cor, para usar fora da faixa: sobre [pageBackground] e
  /// [tint].
  Color inkOnPage(BuildContext context) =>
      _isDark(context) ? _shade(.4, .92) : _shade(.7, .225);

  /// Cores da faixa de número [index] em uma lista de itens. Alternam entre duas
  /// combinações, diferentes entre si e do cabeçalho, que usa [base] e [facet].
  ({Color base, Color facet}) tint(BuildContext context, int index) {
    final isDark = _isDark(context);
    // No claro, a mesma intensidade da cor original, para não ficar neon.
    final saturation = isDark ? .42 : HSLColor.fromColor(base).saturation;
    final (baseLevel, facetLevel) = switch ((isDark, index.isEven)) {
      (false, true) => (.87, .905),
      (false, false) => (.74, .785),
      (true, true) => (.17, .2),
      (true, false) => (.28, .31),
    };
    return (
      base: _shade(saturation, baseLevel),
      facet: _shade(saturation, facetLevel),
    );
  }

  /// Cores de um botão não selecionado com esta categoria.
  ({Color background, Color foreground}) chip(BuildContext context) {
    final isDark = _isDark(context);
    return (
      background: Color.lerp(
        isDark ? AppColors.dark.background : AppColors.light.surface,
        base,
        isDark ? .35 : .26,
      )!,
      foreground: inkOnPage(context),
    );
  }

  Color _shade(double saturation, double lightness) => HSLColor.fromAHSL(
    1,
    HSLColor.fromColor(base).hue,
    saturation,
    lightness,
  ).toColor();

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Fundo de tela com um leve tom desta cor.
  Color pageBackground(BuildContext context) {
    final colors = AppColors.of(context);
    return Color.lerp(
      _isDark(context) ? colors.background : colors.surface,
      base,
      .08,
    )!;
  }
}
