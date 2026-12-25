import 'package:flutter/material.dart';

/// Círculo lapidado com um ícone: uma faceta de outro tom corta o canto. Mostra que
/// a faixa em volta abre outra tela; quem recebe o toque é a faixa.
class AppFacetCircle extends StatelessWidget {
  const AppFacetCircle({
    super.key,
    required this.icon,
    required this.color,
    required this.iconColor,
    this.size = 46,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CirclePainter(
        color: color,
        facetColor: Color.lerp(color, iconColor, .3)!,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Icon(icon, size: size * .56, color: iconColor),
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  const _CirclePainter({required this.color, required this.facetColor});

  final Color color;
  final Color facetColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    canvas.clipPath(Path()..addOval(Offset.zero & size));
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    canvas.drawPath(
      Path()..addPolygon([
        Offset(width, height * .3),
        Offset(width, height),
        Offset(width * .3, height),
      ], true),
      Paint()..color = facetColor,
    );
  }

  @override
  bool shouldRepaint(_CirclePainter old) =>
      old.color != color || old.facetColor != facetColor;
}
