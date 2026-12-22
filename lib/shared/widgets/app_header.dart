import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/app_theme.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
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
/// título e subtítulo. Ocupa a largura toda e passa por baixo da barra de status.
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
    this.style = AppHeaderStyle.slanted,
    this.photo,
  });

  final String title;
  final String? subtitle;

  /// Cor da categoria. Sem ela, usa a cor da marca.
  final CategoryColor? color;
  final List<AppHeaderAction> actions;
  final AppHeaderStyle style;

  /// Fica no topo, com corte inclinado, e o título logo abaixo, sobre a cor.
  final Photo? photo;

  static const double _height = 250;
  static const double _heroHeight = 340;
  static const double _heroFontSize = 104;
  static const double _topPadding = 48;
  static const double _photoHeight = 300;

  /// Quanto a base sobe da esquerda para a direita.
  static const double _slant = 26;

  /// Altura mínima. Em telas baixas (celular deitado), encolhe para sobrar
  /// espaço para o conteúdo.
  static double minHeightOf(BuildContext context, AppHeaderStyle style) =>
      math.min(
        style == AppHeaderStyle.hero ? _heroHeight : _height,
        MediaQuery.sizeOf(context).height * .45,
      );

  TextStyle _titleStyle(TextTheme texts) {
    if (color == null && style != AppHeaderStyle.hero) {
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

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final ink = color?.ink ?? colors.onSecondary;
    final topPadding = math.max(
      _topPadding,
      MediaQuery.viewPaddingOf(context).top,
    );

    // Hora e bateria contrastam com o cabeçalho, e não com o tema. Sobre fotos,
    // ficam claras, com uma sombra atrás.
    final isDark =
        photo != null ||
        ThemeData.estimateBrightnessForColor(ink) == Brightness.light;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlay(
        isDark ? Brightness.dark : Brightness.light,
      ),
      child: CustomPaint(
        painter: _HeaderPainter(
          color: color?.base ?? colors.secondary,
          facetColor: color?.facet ?? colors.secondaryFacet,
          slant: style == AppHeaderStyle.flat ? 0 : _slant,
          isHero: style == AppHeaderStyle.hero,
        ),
        child: photo == null
            ? _plain(context, ink, topPadding)
            : _withPhoto(context, ink, topPadding),
      ),
    );
  }

  Widget _plain(BuildContext context, Color ink, double topPadding) {
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: BoxConstraints(
          minHeight: minHeightOf(context, style),
          // Com ações, o cabeçalho acompanha a lista de largura total.
          maxWidth: actions.isEmpty
              ? AppSizes.maxContentWidth
              : double.infinity,
        ),
        padding: EdgeInsets.only(top: topPadding, bottom: _slant + AppSizes.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [_buttons(context, ink), _titles(context, ink)],
        ),
      ),
    );
  }

  Widget _withPhoto(BuildContext context, Color ink, double topPadding) {
    final photoHeight = math.max(
      topPadding + AppSizes.touchTarget + _slant + AppSizes.md,
      math.min(_photoHeight, MediaQuery.sizeOf(context).height * .4),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: photoHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipPath(
                  clipper: const _PhotoClipper(_slant),
                  child: AppPhoto(photo!),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topPadding + AppSizes.page,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topPadding,
                left: 0,
                right: 0,
                child: _buttons(
                  context,
                  ink,
                  background: color?.base ?? AppColors.of(context).secondary,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            top: AppSizes.sm,
            bottom: _slant + AppSizes.xl,
          ),
          child: _titles(context, ink),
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
            tooltip: 'Voltar',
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
        ],
      ),
    );
  }

  Widget _titles(BuildContext context, Color ink) {
    final texts = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.xs,
        children: [
          AppFittedTitle(
            title,
            style: _titleStyle(texts).copyWith(color: ink),
            maxLines: style == AppHeaderStyle.hero ? 3 : 2,
          ),
          if (subtitle != null)
            Text(subtitle!, style: texts.titleMedium!.copyWith(color: ink)),
        ],
      ),
    );
  }
}

/// Base da foto inclinada para o lado contrário ao da base do cabeçalho.
class _PhotoClipper extends CustomClipper<Path> {
  const _PhotoClipper(this.slant);

  final double slant;

  @override
  Path getClip(Size size) => Path()
    ..addPolygon([
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height - slant),
    ], true);

  @override
  bool shouldReclip(_PhotoClipper old) => old.slant != slant;
}

class _HeaderPainter extends CustomPainter {
  const _HeaderPainter({
    required this.color,
    required this.facetColor,
    required this.slant,
    required this.isHero,
  });

  final Color color;
  final Color facetColor;
  final double slant;
  final bool isHero;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;

    canvas.clipPath(
      Path()..addPolygon([
        Offset.zero,
        Offset(width, 0),
        Offset(width, height - slant),
        Offset(0, height),
      ], true),
    );
    canvas.drawRect(Offset.zero & size, Paint()..color = color);

    if (isHero) return _paintHeroFacets(canvas, size);

    // Faceta de luz: começa em 64% da largura no topo e em 46% na base.
    canvas.drawPath(
      Path()..addPolygon([
        Offset(width * 0.64, 0),
        Offset(width, 0),
        Offset(width, height),
        Offset(width * 0.46, height),
      ], true),
      Paint()..color = facetColor,
    );
  }

  /// Quatro facetas que se encontram em um ponto, como uma pedra vista de cima.
  void _paintHeroFacets(Canvas canvas, Size size) {
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);
    void facet(Color color, List<Offset> points) => canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = color,
    );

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
      oldDelegate.isHero != isHero;
}
