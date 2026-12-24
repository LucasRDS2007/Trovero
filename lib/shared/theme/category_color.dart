import 'package:flutter/material.dart';

import 'package:trovero/l10n/l10n.dart';

import 'app_colors.dart';

/// Cores de uma faixa: fundo, faceta e texto.
typedef BandColors = ({Color base, Color facet, Color ink});

/// Cores que uma categoria pode ter. Cada uma leva o nome de uma pedra.
///
/// São iguais no claro e no escuro: o texto usa sempre [ink], que contrasta com
/// a própria [base].
enum CategoryColor {
  aqua(
    base: Color(0xFF7ED5D8),
    facet: Color(0xFF8BD9DC),
    ink: Color(0xFF0B3F49),
  ),
  blue(
    base: Color(0xFF2D5DB0),
    facet: Color(0xFF255296),
    ink: Color(0xFFE3EDFF),
  ),
  indigo(
    base: Color(0xFF4A4FA8),
    facet: Color(0xFF3F438F),
    ink: Color(0xFFE6E7FF),
  ),
  purple(
    base: Color(0xFF74469F),
    facet: Color(0xFF5E4088),
    ink: Color(0xFFF1E4FF),
  ),
  pink(
    base: Color(0xFFF0A3BF),
    facet: Color(0xFFF2B4CB),
    ink: Color(0xFF4D1029),
  ),
  red(
    base: Color(0xFFB5354D),
    facet: Color(0xFFA4344A),
    ink: Color(0xFFFFE3E6),
  ),
  orange(
    base: Color(0xFFF28C63),
    facet: Color(0xFFF4A17F),
    ink: Color(0xFF47150A),
  ),
  yellow(
    base: Color(0xFFF3B643),
    facet: Color(0xFFF5C365),
    ink: Color(0xFF452C00),
  ),
  lime(
    base: Color(0xFFB4CB5C),
    facet: Color(0xFFC0D478),
    ink: Color(0xFF2C3A05),
  ),
  green(
    base: Color(0xFF1C7A59),
    facet: Color(0xFF186950),
    ink: Color(0xFFDDF7EA),
  );

  const CategoryColor({
    required this.base,
    required this.facet,
    required this.ink,
  });

  /// O nome da pedra.
  String labelIn(AppLocalizations l10n) => switch (this) {
    aqua => l10n.colorAqua,
    blue => l10n.colorBlue,
    indigo => l10n.colorIndigo,
    purple => l10n.colorPurple,
    pink => l10n.colorPink,
    red => l10n.colorRed,
    orange => l10n.colorOrange,
    yellow => l10n.colorYellow,
    lime => l10n.colorLime,
    green => l10n.colorGreen,
  };

  /// Cor salva com o nome [key]. Se não existir mais, usa a primeira.
  static CategoryColor fromKey(String? key) =>
      values.firstWhere((color) => color.key == key, orElse: () => aqua);

  /// Como [fromKey], mas `null` em item sem categoria.
  static CategoryColor? ofCategory(String? key) =>
      key == null ? null : fromKey(key);

  /// Cores da faixa de um item em listas que misturam categorias. Sem [color],
  /// são as de item sem categoria.
  static BandColors bandOf(BuildContext context, CategoryColor? color) {
    final colors = AppColors.of(context);
    return color == null
        ? (base: colors.loose, facet: colors.looseFacet, ink: colors.onLoose)
        : (base: color.base, facet: color.facet, ink: color.ink);
  }

  /// Cores de um painel com um leve tom da categoria, como a faixa de um item.
  static BandColors panelOf(BuildContext context, CategoryColor? color) {
    if (color == null) return bandOf(context, null);
    final tint = color.tint(context, 0);
    return (base: tint.base, facet: tint.facet, ink: color.inkOnPage(context));
  }

  /// Cor viva para desenhar uma joia desta categoria.
  static Color gemOf(BuildContext context, CategoryColor? color) {
    final hsl = HSLColor.fromColor(
      color?.base ?? AppColors.of(context).logoTable,
    );
    return hsl.withSaturation((hsl.saturation + .15).clamp(0, .85)).toColor();
  }

  /// Outro tom das mesmas cores, sempre para longe do texto.
  static BandColors _shifted(BandColors band) {
    final hasLightInk =
        ThemeData.estimateBrightnessForColor(band.ink) == Brightness.light;
    final target = hasLightInk ? Colors.black : Colors.white;
    return (
      base: Color.lerp(band.base, target, .22)!,
      facet: Color.lerp(band.facet, target, .22)!,
      ink: band.ink,
    );
  }

  /// Cores de quem ainda não tem uma categoria: as da marca.
  static BandColors brandBand(BuildContext context) {
    final colors = AppColors.of(context);
    return (
      base: colors.secondary,
      facet: colors.secondaryFacet,
      ink: colors.onSecondary,
    );
  }

  /// Cores da faixa que tem [colors], pela principal. Sem nenhuma, as da marca.
  /// Se ficarem iguais às de [previous], a faixa vizinha, muda um pouco o tom.
  static BandColors mainBandOf(
    BuildContext context,
    List<CategoryColor?> colors, {
    BandColors? previous,
  }) {
    final band = colors.isEmpty
        ? brandBand(context)
        : bandOf(context, colors.first);
    return band.base == previous?.base ? _shifted(band) : band;
  }

  static List<Color> basesOf(
    BuildContext context,
    Iterable<CategoryColor?> colors,
  ) => [for (final color in colors) bandOf(context, color).base];

  /// Cores que acompanham a principal, a primeira de [colors], na capa. Ao lado de
  /// uma foto, usam o segundo tom, para não se emendarem com a faixa vizinha.
  static List<Color> coverOf(
    BuildContext context,
    List<CategoryColor?> colors, {
    required bool hasPhoto,
  }) => [
    for (final color in colors.skip(1))
      hasPhoto ? bandOf(context, color).facet : bandOf(context, color).base,
  ];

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
