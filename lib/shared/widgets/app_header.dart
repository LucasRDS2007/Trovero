import 'package:trovero/l10n/l10n.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_facets.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_options_sheet.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Ação do [AppHeader]: um ícone à direita.
typedef AppHeaderAction = ({
  IconData icon,
  String tooltip,
  VoidCallback onPressed,
});

/// Formatos do [AppHeader].
enum AppHeaderStyle {
  /// Base inclinada, com o conteúdo da tela logo abaixo.
  slanted,

  /// Base reta, para uma lista de faixas se encaixar por cima.
  flat,

  /// Mais alto, com título enorme e mais facetas.
  hero,
}

/// Cabeçalho lapidado: faixa colorida com a base inclinada, botão de voltar,
/// título e subtítulo. Ocupa a largura toda.
///
/// ```dart
/// AppHeader(title: 'Criar conta', subtitle: 'Tudo num lugar só');
/// ```
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.color,
    this.actions = const [],
    this.menu = const [],
    this.style = AppHeaderStyle.slanted,
    this.photo,
    this.coverColors = const [],
    this.isLargeTitle = false,
    this.isLoose = false,
  });

  final String title;
  final String? subtitle;

  /// Cor da categoria. Sem ela, usa a cor da marca.
  final CategoryColor? color;
  final List<AppHeaderAction> actions;

  /// Ações menos usadas, na lista que o botão "⋯" abre.
  final List<AppSheetOption<VoidCallback>> menu;
  final AppHeaderStyle style;

  /// Fica no topo, com corte inclinado, e o título logo abaixo, sobre a cor.
  final Photo? photo;

  /// Sem [photo], ocupam o lugar dela, lado a lado, em uma área mais baixa. Com
  /// [photo], a primeira vira uma face entre ela e o título.
  final List<Color> coverColors;

  bool get hasCover => photo != null || coverColors.isNotEmpty;

  /// Título grande também sem [color].
  final bool isLargeTitle;

  /// Usa as cores de item sem categoria.
  final bool isLoose;

  static const double _height = 212;
  static const double _heroHeight = 302;
  static const double _heroFontSize = 104;
  static const double _topPadding = AppSizes.sm;
  static const double _photoHeight = 264;
  static const double _facetsHeight = 142;

  /// Quanto a base sobe da esquerda para a direita.
  static const double _slant = 26;

  /// Altura da face de cor sobre a foto, no lado direito.
  static const double _photoFacet = 48;

  /// Altura mínima. Em telas baixas (celular deitado), encolhe para sobrar
  /// espaço para o conteúdo.
  static double minHeightOf(BuildContext context, AppHeaderStyle style) =>
      math.min(
        style == AppHeaderStyle.hero ? _heroHeight : _height,
        MediaQuery.sizeOf(context).height * .45,
      );

  TextStyle _titleStyle(TextTheme texts) {
    if (color == null && !isLargeTitle && style != AppHeaderStyle.hero) {
      return texts.displayMedium!;
    }
    final large = texts.displayLarge!;
    // Com foto, ela é o destaque, e não o título.
    if (style != AppHeaderStyle.hero || photo != null) return large;
    return large.copyWith(
      fontSize: _heroFontSize,
      letterSpacing: large.letterSpacing! * _heroFontSize / large.fontSize!,
    );
  }

  BandColors colorsOf(BuildContext context) => color != null || isLoose
      ? CategoryColor.bandOf(context, color)
      : CategoryColor.brandBand(context);

  @override
  Widget build(BuildContext context) {
    if (hasCover) return _withCover(context);
    return CustomPaint(painter: _painterOf(context), child: content(context));
  }

  /// Só as cores, sem a capa.
  Widget background(BuildContext context) =>
      CustomPaint(painter: _painterOf(context));

  /// Botões, título e subtítulo. Sem [showTitle], o título só ocupa o lugar dele.
  Widget content(BuildContext context, {bool showTitle = true}) {
    final ink = colorsOf(context).ink;
    return hasCover
        ? _coverContent(context, ink, showTitle: showTitle)
        : _plain(context, ink, showTitle: showTitle);
  }

  // Os cantos de cada parte, para o `AppBandFlight`, na mesma ordem dos da `AppBand`.

  /// O que aparece do topo: com a base reta, a primeira faixa da lista cobre parte.
  List<Offset> visibleOutline(Size size) {
    final (left, right) = style == AppHeaderStyle.flat
        ? (AppBand.slant, 0.0)
        : (0.0, _slant);
    return [
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height - right),
      Offset(0, size.height - left),
    ];
  }

  /// Faceta de luz: começa em 64% da largura no topo e termina em 46% na base.
  static List<Offset> facetPoints(Size size) => [
    Offset(size.width * .64, 0),
    Offset(size.width, 0),
    Offset(size.width, size.height),
    Offset(size.width * .46, size.height),
  ];

  /// Espaço da foto ou das cores da capa.
  Size coverSize(BuildContext context, double width) =>
      Size(width, _coverHeight(context));

  List<Offset> coverPoints(Size cover) => _coverPoints(cover, cover.height);

  /// A foto termina antes da capa quando há uma face de outra cor sobre ela.
  List<Offset> photoPoints(Size cover) => _coverPoints(
    cover,
    cover.height - (coverColors.isEmpty ? 0 : _photoFacet),
  );

  static List<Offset> _coverPoints(Size cover, double right) => [
    Offset.zero,
    Offset(cover.width, 0),
    Offset(cover.width, right),
    Offset(0, cover.height - _slant),
  ];

  double _coverHeight(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    return math.max(
      _topPadding + AppSizes.touchTarget + _slant + AppSizes.md,
      photo == null
          ? math.min(_facetsHeight, screenHeight * .25)
          : math.min(_photoHeight, screenHeight * .4),
    );
  }

  _HeaderPainter _painterOf(BuildContext context) {
    final (:base, :facet, ink: _) = colorsOf(context);
    return _HeaderPainter(
      color: base,
      facetColor: facet,
      slant: style == AppHeaderStyle.flat ? 0 : _slant,
      coverHeight: hasCover ? _coverHeight(context) : 0,
      coverFacet: photo == null ? null : coverColors.firstOrNull,
      isHero: style == AppHeaderStyle.hero,
    );
  }

  Widget _plain(BuildContext context, Color ink, {required bool showTitle}) {
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: BoxConstraints(
          minHeight: minHeightOf(context, style),
          // Com ações, o cabeçalho acompanha a lista de largura total.
          maxWidth: actions.isEmpty && menu.isEmpty
              ? AppSizes.maxContentWidth
              : double.infinity,
        ),
        padding: const EdgeInsets.only(
          top: _topPadding,
          bottom: _slant + AppSizes.xl,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buttons(context, ink),
            _titles(context, ink, showTitle: showTitle),
          ],
        ),
      ),
    );
  }

  Widget _withCover(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: _coverHeight(context),
          child: photo == null ? AppFacets(coverColors) : AppPhoto(photo!),
        ),
        // Por cima da capa, para não aparecer uma linha entre os dois quando a
        // tela estica ao ser puxada.
        Positioned.fill(child: background(context)),
        content(context),
      ],
    );
  }

  Widget _coverContent(
    BuildContext context,
    Color ink, {
    required bool showTitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: _coverHeight(context),
          padding: const EdgeInsets.only(top: _topPadding),
          alignment: Alignment.topCenter,
          child: _buttons(context, ink, background: colorsOf(context).base),
        ),
        Padding(
          padding: const EdgeInsets.only(
            top: AppSizes.sm,
            bottom: _slant + AppSizes.xl,
          ),
          child: _titles(context, ink, showTitle: showTitle),
        ),
      ],
    );
  }

  Widget _buttons(BuildContext context, Color ink, {Color? background}) {
    return Padding(
      // Alinha o ícone, e não a área de toque, com o título.
      padding: EdgeInsets.symmetric(
        horizontal: background == null ? 8 : AppSizes.md,
      ),
      child: Row(
        // Com fundo, os botões precisam de um respiro entre si.
        spacing: background == null ? 0 : 8,
        children: [
          AppIconButton(
            icon: LucideIcons.chevronLeft,
            tooltip: context.l10n.back,
            color: ink,
            background: background,
            onPressed: () => Navigator.maybePop(context),
          ),
          const Spacer(),
          for (final action in actions)
            AppIconButton(
              icon: action.icon,
              tooltip: action.tooltip,
              color: ink,
              background: background,
              onPressed: action.onPressed,
            ),
          if (menu.isNotEmpty)
            AppIconButton(
              icon: LucideIcons.ellipsis,
              tooltip: context.l10n.moreOptions,
              color: ink,
              background: background,
              onPressed: () => _openMenu(context),
            ),
        ],
      ),
    );
  }

  Future<void> _openMenu(BuildContext context) async {
    final action = await AppOptionsSheet.show(context, options: menu);
    action?.call();
  }

  Widget _titles(BuildContext context, Color ink, {required bool showTitle}) {
    final texts = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.xs,
        children: [
          Opacity(
            opacity: showTitle ? 1 : 0,
            child: AppFittedTitle(
              title,
              style: _titleStyle(texts).copyWith(color: ink),
              maxLines: style == AppHeaderStyle.hero ? 3 : 2,
            ),
          ),
          if (subtitle != null)
            Text(subtitle!, style: texts.titleMedium!.copyWith(color: ink)),
        ],
      ),
    );
  }
}

class _HeaderPainter extends CustomPainter {
  const _HeaderPainter({
    required this.color,
    required this.facetColor,
    required this.slant,
    required this.coverHeight,
    required this.coverFacet,
    required this.isHero,
  });

  final Color color;
  final Color facetColor;
  final double slant;

  /// Espaço da capa no topo, que fica sem pintar. A borda dela é inclinada para
  /// o lado contrário ao da base.
  final double coverHeight;

  /// Face sobre a capa, que cresce da esquerda para a direita.
  final Color? coverFacet;
  final bool isHero;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;

    if (coverFacet != null) {
      // Desce além da borda, e a cor principal cobre o resto: sem frestas.
      canvas.drawPath(
        Path()..addPolygon([
          Offset(0, coverHeight - AppHeader._slant),
          Offset(width, coverHeight - AppHeader._photoFacet),
          Offset(width, coverHeight + 1),
          Offset(0, coverHeight - AppHeader._slant + 1),
        ], true),
        Paint()..color = coverFacet!,
      );
    }

    final outline = Path()
      ..addPolygon([
        Offset(0, coverHeight == 0 ? 0 : coverHeight - AppHeader._slant),
        Offset(width, coverHeight),
        Offset(width, height - slant),
        Offset(0, height),
      ], true);
    // Corta as formas, e não o canvas: o corte do canvas deixa uma linha nas
    // bordas quando a tela estica.
    void draw(Color color, List<Offset> points) => canvas.drawPath(
      Path.combine(
        PathOperation.intersect,
        outline,
        Path()..addPolygon(points, true),
      ),
      Paint()..color = color,
    );
    canvas.drawPath(outline, Paint()..color = color);

    if (isHero) return _paintHeroFacets(draw, size);

    draw(facetColor, AppHeader.facetPoints(size));
  }

  /// Quatro facetas que se encontram em um ponto, como uma pedra vista de cima.
  void _paintHeroFacets(
    void Function(Color color, List<Offset> points) facet,
    Size size,
  ) {
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);

    final center = at(.385, .47);
    facet(Color.lerp(color, const Color(0xFFFFFFFF), .05)!, [
      at(0, 0),
      at(.54, 0),
      center,
      at(0, .32),
    ]);
    facet(Color.lerp(color, facetColor, .45)!, [
      at(.54, 0),
      at(1, 0),
      at(1, .59),
      center,
    ]);
    facet(facetColor, [at(1, .59), at(1, 1), at(.59, 1), center]);
  }

  @override
  bool shouldRepaint(_HeaderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.facetColor != facetColor ||
      oldDelegate.slant != slant ||
      oldDelegate.coverHeight != coverHeight ||
      oldDelegate.coverFacet != coverFacet ||
      oldDelegate.isHero != isHero;
}
