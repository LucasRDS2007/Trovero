import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/widgets/app_band.dart';

/// Faixas apagadas que preenchem uma tela vazia, logo abaixo de uma `AppBand`.
class AppGhostBands extends StatelessWidget {
  const AppGhostBands({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: _GhostPainter(AppColors.of(context)),
    );
  }
}

class _GhostPainter extends CustomPainter {
  const _GhostPainter(this.colors);

  final AppColors colors;

  static const double _bandHeight = 128;

  @override
  void paint(Canvas canvas, Size size) {
    final band = Size(size.width, _bandHeight);
    var index = 1;
    // Começa um encaixe acima, sobre a base da faixa anterior.
    for (
      var top = -AppBand.slant;
      top < size.height;
      top += _bandHeight - AppBand.slant
    ) {
      final (color, facet) = index.isOdd
          ? (colors.ghost, colors.ghostFacet)
          : (colors.ghostAlt, colors.ghostAltFacet);
      canvas
        ..save()
        ..translate(0, top)
        ..clipPath(AppBand.outline(band, index))
        ..drawRect(Offset.zero & band, Paint()..color = color)
        ..drawPath(AppBand.facet(band, index), Paint()..color = facet)
        ..restore();
      index++;
    }
  }

  @override
  bool shouldRepaint(_GhostPainter old) => old.colors != colors;
}
