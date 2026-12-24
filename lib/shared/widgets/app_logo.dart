import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';

/// Símbolo do Trovero: a pedra lapidada com a letra T.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 84});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: context.l10n.logoLabel,
      child: CustomPaint(
        size: Size.square(size),
        painter: _LogoPainter(AppColors.of(context)),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.colors);

  /// Lado do quadro em que os pontos abaixo foram desenhados.
  static const double _artboard = 120;

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _artboard);

    void facet(Color color, List<Offset> points) {
      canvas.drawPath(Path()..addPolygon(points, true), Paint()..color = color);
    }

    facet(colors.logoLeft, const [
      Offset(5, 44),
      Offset(49, 96.8),
      Offset(53, 90),
      Offset(53, 42),
      Offset(8, 42),
    ]);
    facet(colors.logoRight, const [
      Offset(115, 44),
      Offset(71, 96.8),
      Offset(67, 90),
      Offset(67, 42),
      Offset(112, 42),
    ]);
    facet(colors.logoTopLeft, const [
      Offset(32, 14),
      Offset(5, 44),
      Offset(40, 44),
      Offset(40, 30),
    ]);
    facet(colors.logoTopRight, const [
      Offset(88, 14),
      Offset(115, 44),
      Offset(80, 44),
      Offset(80, 30),
    ]);
    // O "T", por cima das outras facetas.
    facet(colors.logoTable, const [
      Offset(32, 14),
      Offset(88, 14),
      Offset(95, 44),
      Offset(71, 44),
      Offset(71, 96.8),
      Offset(60, 110),
      Offset(49, 96.8),
      Offset(49, 44),
      Offset(25, 44),
    ]);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => oldDelegate.colors != colors;
}
