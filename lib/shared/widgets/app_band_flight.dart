import 'package:flutter/material.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_facets.dart';
import 'package:trovero/shared/widgets/app_header.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Um título, onde ele está dentro da faixa ou do topo e o tamanho da letra.
typedef FlightTitle = ({Widget widget, Rect rect, double fontSize});

/// O meio do caminho entre uma [AppBand] e o [AppHeader] que ela abre. Cada canto do
/// contorno, da faceta e da foto vai de um lugar ao outro.
///
/// Use pelo `AppBandHero`.
class AppBandFlight extends StatelessWidget {
  const AppBandFlight({
    super.key,
    required this.animation,
    required this.band,
    required this.bandSize,
    required this.bandTitle,
    required this.header,
    required this.headerSize,
    required this.headerTitle,
  });

  /// 0 na faixa e 1 no topo.
  final Animation<double> animation;
  final AppBand band;
  final Size bandSize;
  final FlightTitle bandTitle;
  final AppHeader header;
  final Size headerSize;
  final FlightTitle headerTitle;

  static const Interval _bandLeaves = Interval(0, .16);
  static const Interval _titleArrives = Interval(.04, .16);
  static const Interval _headerArrives = Interval(.5, 1);

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) =>
              _at(context, animation.value.clamp(0.0, 1.0)),
        ),
      ),
    );
  }

  Widget _at(BuildContext context, double t) {
    final colors = header.colorsOf(context);
    final hasCover = band.hasCover && header.hasCover;
    // Onde o título está agora.
    final title = Offset.lerp(
      bandTitle.rect.topLeft,
      headerTitle.rect.topLeft,
      t,
    )!;

    return ClipPath(
      clipper: _Polygon(
        _lerp(
          band.visibleOutline(bandSize),
          header.visibleOutline(headerSize),
          t,
        ),
      ),
      child: Stack(
        // As partes têm o tamanho de um dos lados, e o contorno corta a sobra.
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ColoredBox(color: Color.lerp(band.color, colors.base, t)!),
          ),
          Positioned.fill(
            child: ClipPath(
              clipper: _Polygon(
                _lerp(
                  band.facetPoints(bandSize),
                  AppHeader.facetPoints(headerSize),
                  t,
                ),
              ),
              child: ColoredBox(
                color: Color.lerp(
                  band.visibleFacetColor ?? band.color,
                  colors.facet,
                  t,
                )!,
              ),
            ),
          ),
          if (header.style == AppHeaderStyle.hero)
            _headerPart(t, _headerArrives, header.background(context)),
          if (hasCover) ..._cover(context, t),
          _part(
            offset: title - bandTitle.rect.topLeft,
            size: bandSize,
            opacity: 1 - _bandLeaves.transform(t),
            child: Padding(
              padding: band.contentPadding(bandSize.width),
              child: Align(alignment: Alignment.centerLeft, child: band.child),
            ),
          ),
          _part(
            offset: title,
            size: headerTitle.rect.size,
            opacity: _titleArrives.transform(t),
            scale: bandTitle.fontSize / headerTitle.fontSize * (1 - t) + t,
            child: headerTitle.widget,
          ),
          _headerPart(
            t,
            _headerArrives,
            header.content(context, showTitle: false),
          ),
        ],
      ),
    );
  }

  /// A foto ou as cores da capa. Com foto, a face de outra cor fica por baixo dela.
  List<Widget> _cover(BuildContext context, double t) {
    final cover = header.coverSize(context, headerSize.width);
    final photo = band.photo;
    final outer = _lerp(
      band.coverPoints(bandSize),
      header.coverPoints(cover),
      t,
    );
    if (photo == null) {
      return [
        _clipped(outer, [
          AppFacets(band.coverColors),
          Opacity(opacity: t, child: AppFacets(header.coverColors)),
        ]),
      ];
    }

    final hasFace = band.coverColors.isNotEmpty;
    return [
      if (hasFace)
        _clipped(outer, [
          ColoredBox(
            color: Color.lerp(
              band.coverColors.first,
              header.coverColors.firstOrNull ?? band.coverColors.first,
              t,
            )!,
          ),
        ]),
      _clipped(
        _lerp(band.photoPoints(bandSize), header.photoPoints(cover), t),
        // No topo, a face de cor cobre um pedaço da foto, que não muda de tamanho.
        rect: Rect.lerp(
          _boundsOf(band.photoPoints(bandSize)),
          Offset.zero & cover,
          t,
        ),
        [
          // A da faixa já está carregada e aparece enquanto a maior não chega.
          AppPhoto(
            photo,
            loadSize: Size(AppBand.photoWidth(bandSize.width), bandSize.height),
          ),
          AppPhoto(header.photo ?? photo, loadSize: cover),
        ],
      ),
    ];
  }

  static Rect _boundsOf(List<Offset> points) =>
      (Path()..addPolygon(points, true)).getBounds();

  /// [children] em [rect], cortados por [points]. Sem ele, no retângulo em volta deles.
  Widget _clipped(List<Offset> points, List<Widget> children, {Rect? rect}) {
    final bounds = rect ?? _boundsOf(points);
    return Positioned.fromRect(
      rect: bounds,
      child: ClipPath(
        clipper: _Polygon([for (final point in points) point - bounds.topLeft]),
        child: Stack(fit: StackFit.expand, children: children),
      ),
    );
  }

  Widget _headerPart(double t, Interval interval, Widget child) => _part(
    offset: Offset.zero,
    size: headerSize,
    opacity: interval.transform(t),
    child: child,
  );

  Widget _part({
    required Offset offset,
    required Size size,
    required double opacity,
    required Widget child,
    double scale = 1,
  }) {
    return Positioned.fromRect(
      rect: offset & size,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          alignment: Alignment.topLeft,
          child: child,
        ),
      ),
    );
  }

  static List<Offset> _lerp(List<Offset> from, List<Offset> to, double t) => [
    for (final (index, point) in from.indexed)
      Offset.lerp(point, to[index], t)!,
  ];
}

class _Polygon extends CustomClipper<Path> {
  const _Polygon(this.points);

  final List<Offset> points;

  @override
  Path getClip(Size size) => Path()..addPolygon(points, true);

  @override
  bool shouldReclip(_Polygon old) => old.points != points;
}
