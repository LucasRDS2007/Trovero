import 'package:flutter/material.dart';

/// Cores lado a lado, com cortes inclinados, como faces de uma pedra. Preenche o
/// espaço disponível.
class AppFacets extends StatelessWidget {
  const AppFacets(this.colors, {super.key});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _FacetsPainter(colors));
}

class _FacetsPainter extends CustomPainter {
  const _FacetsPainter(this.colors);

  final List<Color> colors;

  /// Inclinação dos cortes, em fração da altura.
  static const double _lean = .31;

  @override
  void paint(Canvas canvas, Size size) {
    final lean = size.height * _lean / 2;
    final width = size.width / colors.length;

    // Cada cor vai até o fim, e a seguinte cobre o resto: sem frestas.
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.first);
    for (final (index, color) in colors.indexed.skip(1)) {
      canvas.drawPath(
        Path()..addPolygon([
          Offset(width * index + lean, 0),
          Offset(size.width, 0),
          Offset(size.width, size.height),
          Offset(width * index - lean, size.height),
        ], true),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_FacetsPainter old) => old.colors != colors;
}
