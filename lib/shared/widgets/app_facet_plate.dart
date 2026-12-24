import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';

/// Placa inclinada com o ícone em uma faceta à esquerda e o conteúdo ao lado. É a
/// forma do que flutua sobre as listas: o botão de adicionar e os avisos.
class AppFacetPlate extends StatelessWidget {
  const AppFacetPlate({
    super.key,
    required this.icon,
    required this.child,
    required this.color,
    required this.facetColor,
    required this.iconColor,
    this.onTap,
  });

  final IconData icon;

  /// Sem largura, sobra só a faceta do ícone.
  final Widget child;

  final Color color;
  final Color facetColor;
  final Color iconColor;
  final VoidCallback? onTap;

  static const double height = 56;
  static const double facetWidth = 60;

  /// Tempo para a placa abrir ou recolher, aos poucos dos dois lados.
  static const Duration foldDuration = Duration(milliseconds: 400);
  static const Curve foldCurve = Curves.easeInOutCubic;

  /// Quanto os lados inclinam, como a faceta da barra de baixo.
  static const double _lean = 10;

  static Path _outline(Size size, double width) => Path()
    ..addPolygon([
      const Offset(_lean, 0),
      Offset(width, 0),
      Offset(width - _lean, size.height),
      Offset(0, size.height),
    ], true);

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _PlateClipper(),
      child: Material(
        color: color,
        child: CustomPaint(
          painter: _FacetPainter(facetColor),
          foregroundPainter: _EdgePainter(AppColors.of(context).background),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: height),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: facetWidth,
                      child: Icon(icon, size: 23, color: iconColor),
                    ),
                    Flexible(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O conteúdo da placa abrindo da faceta para a direita: [openness] vai de 0 a 1.
class AppFacetFold extends StatelessWidget {
  const AppFacetFold({super.key, required this.openness, required this.child});

  final double openness;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: openness,
        heightFactor: 1,
        child: child,
      ),
    );
  }
}

class _PlateClipper extends CustomClipper<Path> {
  const _PlateClipper();

  @override
  Path getClip(Size size) => AppFacetPlate._outline(size, size.width);

  @override
  bool shouldReclip(_PlateClipper oldClipper) => false;
}

class _FacetPainter extends CustomPainter {
  const _FacetPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    AppFacetPlate._outline(size, AppFacetPlate.facetWidth),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_FacetPainter oldDelegate) => oldDelegate.color != color;
}

/// Linha sutil em volta, como entre as faixas: a cor de trás pode ser parecida.
class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    AppFacetPlate._outline(size, size.width),
    Paint()
      ..color = color.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      // Metade fica fora do corte.
      ..strokeWidth = 3,
  );

  @override
  bool shouldRepaint(_EdgePainter oldDelegate) => oldDelegate.color != color;
}
