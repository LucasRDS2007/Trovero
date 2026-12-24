import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:trovero/features/items/views/widgets/gem_burst_painter.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// O sorteado. Começa igual à [band] em que a roleta parou, no centro do espaço, e se
/// abre: a foto cresce, ou aparece uma pedra com o ícone da categoria, entre raios e
/// brilhos.
class ItemDrawWinner extends StatelessWidget {
  const ItemDrawWinner({
    super.key,
    required this.reveal,
    required this.band,
    required this.bandHeight,
    required this.colors,
    required this.gemColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Animation<double> reveal;
  final AppBand band;
  final double bandHeight;
  final BandColors colors;

  /// Cor dos raios (ver `CategoryColor.gemOf`).
  final Color gemColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  // As etapas, em ordem.
  static const Interval _glint = Interval(0, .3, curve: Curves.easeInOut);
  static const Interval _bandLeaves = Interval(.1, .25);
  static const Interval _opens = Interval(
    .12,
    .55,
    curve: Curves.easeInOutCubic,
  );
  static const Interval _gemArrives = Interval(
    .35,
    .7,
    curve: Curves.easeOutBack,
  );
  static const Interval _textArrives = Interval(
    .4,
    .65,
    curve: Curves.easeOutCubic,
  );

  /// Altura aberta, em relação à largura.
  static const double _openRatio = 1.3;

  /// Diferença entre os dois lados do corte embaixo da foto.
  static const double _artLean = 34;
  static const double _maxGem = 168;
  static const double _minGem = 56;

  @override
  Widget build(BuildContext context) {
    // No escuro, a cor pura quase some no fundo.
    final light = Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(gemColor, AppColors.dark.textPrimary, .5)!
        : gemColor;

    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: reveal,
        builder: (context, _) {
          final t = reveal.value;
          // Ao recolher, sem raios de novo.
          final burst = reveal.status == AnimationStatus.reverse ? 1.0 : t;
          return Visibility(
            // Já existe durante a volta, sem aparecer, para a foto estar pronta.
            visible: t > 0,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _burst(GemBurstPainter(burst, light, hasSparkles: false)),
                _slab(context, constraints.biggest, t),
                _burst(GemBurstPainter(burst, light, hasRays: false)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _burst(GemBurstPainter painter) => Positioned.fill(
    child: IgnorePointer(child: CustomPaint(painter: painter)),
  );

  Widget _slab(BuildContext context, Size space, double t) {
    final opening = _opens.transform(t);
    final openHeight = math.max(
      bandHeight,
      math.min(space.height, space.width * _openRatio),
    );
    final size = Size(
      space.width,
      lerpDouble(bandHeight, openHeight, opening)!,
    );
    final bandSize = Size(space.width, bandHeight);
    // O texto fica embaixo, em uma área do tamanho da faixa.
    final artHeight = openHeight - bandHeight + AppBand.slant / 2;

    return Positioned(
      top: (space.height - size.height) / 2,
      left: 0,
      right: 0,
      height: size.height,
      child: Semantics(
        container: true,
        button: true,
        child: ClipPath(
          clipper: _Polygon(
            band.visibleOutline(bandSize),
            band.visibleOutline(Size(space.width, openHeight)),
            opening,
          ),
          child: Material(
            color: colors.base,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (band.photo case final photo?)
                    _photo(photo, bandSize, artHeight, opening)
                  else ...[
                    _facet(bandSize, Size(space.width, openHeight), opening),
                    _gem(space.width, artHeight, t),
                  ],
                  _bandContent(bandSize, t),
                  _text(context, t),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _GlintPainter(_glint.transform(t), colors.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(Photo photo, Size bandSize, double artHeight, double opening) {
    final width = bandSize.width;
    final closed = band.photoPoints(bandSize);
    final (left, right) = band.index.isEven ? (_artLean, 0.0) : (0.0, _artLean);
    final open = [
      Offset.zero,
      Offset(width, 0),
      Offset(width, artHeight - right),
      Offset(0, artHeight - left),
    ];
    final bounds = Rect.lerp(
      _Polygon.boundsOf(closed),
      Offset.zero & Size(width, artHeight),
      opening,
    )!;

    return Positioned.fromRect(
      rect: bounds,
      child: ClipPath(
        clipper: _Polygon(closed, open, opening, origin: bounds.topLeft),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // A da faixa já está carregada e aparece enquanto a maior não chega.
            AppPhoto(
              photo,
              loadSize: Size(AppBand.photoWidth(width), bandSize.height),
            ),
            AppPhoto(photo, loadSize: Size(width, artHeight)),
          ],
        ),
      ),
    );
  }

  Widget _facet(Size bandSize, Size openSize, double opening) {
    return Positioned.fill(
      child: ClipPath(
        clipper: _Polygon(
          band.facetPoints(bandSize),
          band.facetPoints(openSize),
          opening,
        ),
        child: ColoredBox(color: colors.facet),
      ),
    );
  }

  Widget _gem(double width, double artHeight, double t) {
    // A borda de cima é inclinada e come um pedaço do espaço.
    final room = artHeight - AppBand.slant;
    final size = math.min(room * .8, _maxGem);
    if (size < _minGem) return const SizedBox.shrink();

    return Positioned(
      top: AppBand.slant + (room - size) / 2,
      left: (width - size) / 2,
      width: size,
      height: size,
      child: Transform.scale(
        scale: _gemArrives.transform(t),
        child: CustomPaint(
          painter: _GemPainter(colors),
          child: Icon(icon, size: size * .36, color: colors.base),
        ),
      ),
    );
  }

  /// O que a faixa mostrava, que some quando ela começa a se abrir.
  Widget _bandContent(Size bandSize, double t) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: bandSize.height,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: 1 - _bandLeaves.transform(t),
          child: Padding(
            padding: band.contentPadding(bandSize.width),
            child: Align(alignment: Alignment.centerLeft, child: band.child),
          ),
        ),
      ),
    );
  }

  Widget _text(BuildContext context, double t) {
    final texts = Theme.of(context).textTheme;
    final arrival = _textArrives.transform(t);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: bandHeight,
      child: Opacity(
        opacity: arrival,
        child: Transform.translate(
          offset: Offset(0, AppSizes.xl * (1 - arrival)),
          child: Padding(
            padding: AppBand.padding,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppFittedTitle(
                  title,
                  style: texts.headlineMedium!.copyWith(color: colors.ink),
                  isHeader: false,
                ),
                Text(
                  subtitle,
                  style: texts.titleSmall!.copyWith(color: colors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Recorte que vai dos cantos [from] aos cantos [to].
class _Polygon extends CustomClipper<Path> {
  const _Polygon(this.from, this.to, this.t, {this.origin = Offset.zero});

  final List<Offset> from;
  final List<Offset> to;
  final double t;

  /// Onde o recorte está em relação aos cantos.
  final Offset origin;

  static Rect boundsOf(List<Offset> points) =>
      (Path()..addPolygon(points, true)).getBounds();

  @override
  Path getClip(Size size) => Path()
    ..addPolygon([
      for (final (index, point) in from.indexed)
        Offset.lerp(point, to[index], t)! - origin,
    ], true);

  @override
  bool shouldReclip(_Polygon old) =>
      old.t != t || old.origin != origin || old.to != to;
}

/// Reflexo inclinado que cruza a faixa da esquerda para a direita, como um corte.
class _GlintPainter extends CustomPainter {
  const _GlintPainter(this.progress, this.color);

  final double progress;
  final Color color;

  static const double _width = 56;
  static const double _lean = 48;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    const reach = _width + _lean;
    final x = -reach + (size.width + reach) * progress;
    canvas.drawPath(
      Path()..addPolygon([
        Offset(x + _lean, 0),
        Offset(x + _lean + _width, 0),
        Offset(x + _width, size.height),
        Offset(x, size.height),
      ], true),
      Paint()..color = color.withValues(alpha: .4),
    );
  }

  @override
  bool shouldRepaint(_GlintPainter old) =>
      old.progress != progress || old.color != color;
}

/// Pedra de seis lados, com uma face lisa no centro.
class _GemPainter extends CustomPainter {
  const _GemPainter(this.colors);

  final BandColors colors;

  static const double _table = .62;

  /// Quanto cada face puxa para a cor do texto, a partir da de cima à direita.
  static const List<double> _light = [.62, .42, .28, .2, .34, .5];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    List<Offset> corners(double radius) => [
      for (var index = 0; index < 6; index++)
        Offset.fromDirection(math.pi * (index / 3 - .5), radius),
    ];
    final outer = corners(radius);
    final inner = corners(radius * _table);

    // Por baixo, para não sobrar fresta entre as faces.
    canvas.drawPath(
      Path()..addPolygon(outer, true),
      Paint()..color = _shade(.35),
    );
    for (var index = 0; index < 6; index++) {
      final next = (index + 1) % 6;
      canvas.drawPath(
        Path()..addPolygon([
          outer[index],
          outer[next],
          inner[next],
          inner[index],
        ], true),
        Paint()..color = _shade(_light[index]),
      );
    }
    canvas.drawPath(
      Path()..addPolygon(inner, true),
      Paint()..color = colors.ink,
    );
  }

  Color _shade(double amount) => Color.lerp(colors.base, colors.ink, amount)!;

  @override
  bool shouldRepaint(_GemPainter old) => old.colors != colors;
}
