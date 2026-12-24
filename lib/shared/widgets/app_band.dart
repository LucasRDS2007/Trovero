import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_facets.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Faixa lapidada: um bloco de largura total com as bordas inclinadas e uma
/// faceta de outra cor. É a forma base das listas do Trovero.
///
/// A inclinação e a faceta variam com o [index], para faixas vizinhas se
/// encaixarem. Para uma lista delas, use `AppBandList`.
///
/// A altura acompanha o conteúdo, a partir de [minHeight].
class AppBand extends StatelessWidget {
  const AppBand({
    super.key,
    required this.color,
    required this.child,
    this.facetColor,
    this.photo,
    this.coverColors = const [],
    this.index = 0,
    this.minHeight = 0,
    this.closed = false,
    this.hasDivider = false,
    this.onTap,
  });

  final Color color;

  /// Sem ela, a faixa fica lisa.
  final Color? facetColor;

  /// Ocupa uma faceta à direita. O conteúdo fica no espaço que sobra.
  final Photo? photo;

  /// Sem [photo], ocupam o lugar dela, lado a lado. Com [photo], a primeira vira
  /// uma face entre ela e o conteúdo, e [color] fica lisa.
  final List<Color> coverColors;
  final Widget child;
  final int index;
  final double minHeight;

  /// Inclina também a base, para uma faixa sem outra embaixo.
  final bool closed;

  /// Linha sutil na borda de cima, para separar da faixa anterior.
  final bool hasDivider;

  final VoidCallback? onTap;

  /// Diferença de altura entre os dois lados de uma borda inclinada.
  static const double slant = 24;

  static const EdgeInsets padding = EdgeInsets.fromLTRB(
    AppSizes.xl,
    22,
    AppSizes.xl,
    20,
  );

  /// Onde a faceta começa no topo e termina na base, em fração da largura.
  static const List<(double, double)> _facets = [
    (.64, .46),
    (.38, .49),
    (.77, .67),
    (.28, .44),
    (.56, .41),
    (.46, .54),
  ];

  /// Altura mínima indicada para uma faixa com foto.
  static const double photoHeight = 156;

  /// Diferença entre o topo e a base do corte da foto.
  static const double _photoLean = 34;

  /// Largura da face de cor encostada na foto.
  static const double _photoFacet = 22;

  /// Largura da foto em uma faixa de largura [width], no lado maior.
  static double photoWidth(double width) => math.min(width * .4, 260);

  /// Cantos da foto, que também alterna o lado da inclinação.
  static List<Offset> _photoPoints(Size size, int index) {
    final (top, bottom) = index.isEven ? (_photoLean, 0.0) : (0.0, _photoLean);
    return [
      Offset(top, 0),
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(bottom, size.height),
    ];
  }

  /// Altura da borda de cima, à esquerda e à direita.
  static (double, double) _topOf(int index) =>
      index.isEven ? (slant, 0) : (0, slant);

  /// Contorno da faixa.
  static Path outline(Size size, int index, {bool closed = false}) {
    final Size(:width, :height) = size;
    final (left, right) = _topOf(index);
    return Path()..addPolygon([
      Offset(0, left),
      Offset(width, right),
      Offset(width, closed ? height - slant + right : height),
      Offset(0, closed ? height - slant + left : height),
    ], true);
  }

  /// Área da faceta, a ser recortada pelo contorno.
  static Path facet(Size size, int index) =>
      Path()..addPolygon(_facetPoints(size, index), true);

  static List<Offset> _facetPoints(Size size, int index) {
    final (top, bottom) = _facets[index % _facets.length];
    return [
      Offset(size.width * top, 0),
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(size.width * bottom, size.height),
    ];
  }

  bool get hasCover => photo != null || coverColors.isNotEmpty;
  bool get _hasPhotoFacet => photo != null && coverColors.isNotEmpty;
  Color? get visibleFacetColor => _hasPhotoFacet ? null : facetColor;

  /// Largura da capa, com a face encostada na foto.
  double _coverWidth(double width) =>
      photoWidth(width) + (_hasPhotoFacet ? _photoFacet : 0);

  EdgeInsets contentPadding(double width) => hasCover
      ? padding.copyWith(right: _coverWidth(width) + AppSizes.xs)
      : padding;

  // Os cantos de cada parte, para o `AppBandFlight`. Sempre quatro: começam em cima,
  // à esquerda, e seguem o relógio.

  /// O que aparece da faixa na lista: a seguinte cobre a base dela.
  List<Offset> visibleOutline(Size size) {
    final (left, right) = _topOf(index);
    final (baseLeft, baseRight) = _topOf(closed ? index : index + 1);
    final base = size.height - slant;
    return [
      Offset(0, left),
      Offset(size.width, right),
      Offset(size.width, base + baseRight),
      Offset(0, base + baseLeft),
    ];
  }

  List<Offset> facetPoints(Size size) => _facetPoints(size, index);

  List<Offset> photoPoints(Size size) => _onRight(photoWidth(size.width), size);

  List<Offset> coverPoints(Size size) =>
      _onRight(_coverWidth(size.width), size);

  List<Offset> _onRight(double width, Size size) => [
    for (final point in _photoPoints(Size(width, size.height), index))
      point.translate(size.width - width, 0),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      child: ClipPath(
        clipper: _BandClipper(index, closed),
        child: CustomPaint(
          painter: _BandPainter(color, visibleFacetColor, index),
          foregroundPainter: hasDivider
              ? _DividerPainter(AppColors.of(context).background, index)
              : null,
          child: hasCover
              ? LayoutBuilder(
                  builder: (context, constraints) =>
                      _withCover(constraints.maxWidth),
                )
              : _content(padding),
        ),
      ),
    );
  }

  Widget _withCover(double bandWidth) {
    return Stack(
      // Repassa a altura da faixa, para o conteúdo ficar no meio.
      fit: StackFit.passthrough,
      children: [
        if (_hasPhotoFacet)
          Positioned(
            top: 0,
            right: 0,
            bottom: 0,
            width: _coverWidth(bandWidth),
            child: ClipPath(
              clipper: _PhotoClipper(index),
              child: ColoredBox(color: coverColors.first),
            ),
          ),
        Positioned(
          top: 0,
          right: 0,
          bottom: 0,
          width: photoWidth(bandWidth),
          child: ClipPath(
            clipper: _PhotoClipper(index),
            child: photo == null ? AppFacets(coverColors) : AppPhoto(photo!),
          ),
        ),
        _content(contentPadding(bandWidth)),
      ],
    );
  }

  Widget _content(EdgeInsets padding) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: padding,
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _BandClipper extends CustomClipper<Path> {
  const _BandClipper(this.index, this.closed);

  final int index;
  final bool closed;

  @override
  Path getClip(Size size) => AppBand.outline(size, index, closed: closed);

  @override
  bool shouldReclip(_BandClipper old) =>
      old.index != index || old.closed != closed;
}

class _PhotoClipper extends CustomClipper<Path> {
  const _PhotoClipper(this.index);

  final int index;

  @override
  Path getClip(Size size) =>
      Path()..addPolygon(AppBand._photoPoints(size, index), true);

  @override
  bool shouldReclip(_PhotoClipper old) => old.index != index;
}

class _DividerPainter extends CustomPainter {
  const _DividerPainter(this.color, this.index);

  final Color color;
  final int index;

  /// A metade de cima fica fora da faixa e não aparece.
  static const double _width = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final (left, right) = AppBand._topOf(index);
    canvas.drawLine(
      Offset(0, left),
      Offset(size.width, right),
      Paint()
        ..color = color.withValues(alpha: .55)
        ..strokeWidth = _width,
    );
  }

  @override
  bool shouldRepaint(_DividerPainter old) =>
      old.color != color || old.index != index;
}

class _BandPainter extends CustomPainter {
  const _BandPainter(this.color, this.facetColor, this.index);

  final Color color;
  final Color? facetColor;
  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    if (facetColor != null) {
      canvas.drawPath(AppBand.facet(size, index), Paint()..color = facetColor!);
    }
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.facetColor != facetColor || old.index != index;
}
