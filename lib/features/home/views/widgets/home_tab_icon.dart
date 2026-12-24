import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';

/// Ícone de uma área: em linha e, quando escolhida, lapidado em facetas.
class HomeTabIcon extends StatelessWidget {
  const HomeTabIcon({
    super.key,
    required this.tab,
    required this.selection,
    required this.color,
    required this.selectedColor,
    required this.background,
  });

  final HomeTab tab;

  /// De 0 (outra área está aberta) a 1 (esta está).
  final double selection;
  final Color color;
  final Color selectedColor;

  /// O que fica atrás do ícone escolhido, para o tom das facetas mais escuras.
  final Color background;

  static const double _size = 24;

  IconData get _outline => switch (tab) {
    HomeTab.categories => LucideIcons.layoutGrid,
    HomeTab.collections => LucideIcons.layers,
    HomeTab.profile => LucideIcons.userRound,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (selection < 1)
            Opacity(
              opacity: 1 - selection,
              child: Icon(_outline, size: _size, color: color),
            ),
          if (selection > 0)
            Opacity(
              opacity: selection,
              child: Transform.scale(
                scale: .7 + .3 * selection,
                child: CustomPaint(
                  painter: _FacetsPainter(
                    tab,
                    light: selectedColor,
                    dark: Color.lerp(selectedColor, background, .38)!,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FacetsPainter extends CustomPainter {
  const _FacetsPainter(this.tab, {required this.light, required this.dark});

  /// Lado do quadro em que os pontos abaixo foram desenhados.
  static const double _artboard = 24;

  final HomeTab tab;
  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _artboard);

    void facet(Color color, List<Offset> points) => canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = color,
    );

    switch (tab) {
      case HomeTab.categories:
        for (final corner in const [
          Offset(2, 2),
          Offset(13, 2),
          Offset(2, 13),
          Offset(13, 13),
        ]) {
          facet(light, [
            corner,
            corner + const Offset(9, 0),
            corner + const Offset(0, 9),
          ]);
          facet(dark, [
            corner + const Offset(9, 0),
            corner + const Offset(9, 9),
            corner + const Offset(0, 9),
          ]);
        }
      case HomeTab.collections:
        facet(light, const [Offset(12, 1), Offset(1, 6.5), Offset(12, 12)]);
        facet(dark, const [Offset(12, 1), Offset(23, 6.5), Offset(12, 12)]);
        for (final y in const [0.0, 5.5]) {
          facet(light, [
            Offset(1, 12 + y),
            Offset(4, 10.5 + y),
            Offset(12, 14.5 + y),
            Offset(12, 17.5 + y),
          ]);
          facet(dark, [
            Offset(23, 12 + y),
            Offset(20, 10.5 + y),
            Offset(12, 14.5 + y),
            Offset(12, 17.5 + y),
          ]);
        }
      case HomeTab.profile:
        facet(light, const [
          Offset(12, 1.5),
          Offset(7.5, 3.5),
          Offset(6, 7.5),
          Offset(7.5, 11.5),
          Offset(12, 13),
        ]);
        facet(dark, const [
          Offset(12, 1.5),
          Offset(16.5, 3.5),
          Offset(18, 7.5),
          Offset(16.5, 11.5),
          Offset(12, 13),
        ]);
        facet(light, const [
          Offset(12, 15),
          Offset(6.5, 15),
          Offset(3, 18),
          Offset(2, 22.5),
          Offset(12, 22.5),
        ]);
        facet(dark, const [
          Offset(12, 15),
          Offset(17.5, 15),
          Offset(21, 18),
          Offset(22, 22.5),
          Offset(12, 22.5),
        ]);
    }
  }

  @override
  bool shouldRepaint(_FacetsPainter oldDelegate) =>
      oldDelegate.tab != tab ||
      oldDelegate.light != light ||
      oldDelegate.dark != dark;
}
