import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// Anel com um rubi: a marca de Quero muito. As cores são sempre as mesmas, para
/// achar os marcados em qualquer categoria.
class ItemWantedIcon extends StatelessWidget {
  const ItemWantedIcon({super.key, this.size = 24, this.isOn = true});

  final double size;

  /// Desligado, fica apagado.
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isOn ? 1 : .4,
      child: CustomPaint(
        size: Size.square(size),
        painter: const _RingPainter(),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  /// Lado do quadro em que os pontos foram desenhados.
  static const double _artboard = 100;

  static const Offset _center = Offset(50, 66);
  static const double _outer = 33;
  static const double _inner = 21;

  /// Luz de cada face do aro, no sentido do relógio, a partir da direita.
  static const List<int> _lights = [2, 1, 0, 0, 0, 1, 1, 2];

  static final List<Color> _gold = _tonesOf(CategoryColor.yellow.base);
  static final List<Color> _ruby = _tonesOf(
    Color.lerp(CategoryColor.red.base, Colors.white, .18)!,
  );

  /// Claro, médio e escuro.
  static List<Color> _tonesOf(Color color) => [
    Color.lerp(color, Colors.white, .42)!,
    color,
    Color.lerp(color, Colors.black, .22)!,
  ];

  static Offset _corner(int index, double radius) =>
      _center + Offset.fromDirection((index + .5) * math.pi / 4, radius);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _artboard);
    void face(Color color, List<Offset> corners) => canvas.drawPath(
      Path()..addPolygon(corners, true),
      Paint()..color = color,
    );

    for (final (index, light) in _lights.indexed) {
      face(_gold[light], [
        _corner(index, _outer),
        _corner(index + 1, _outer),
        _corner(index + 1, _inner),
        _corner(index, _inner),
      ]);
    }
    const tip = Offset(50, 44);
    face(_ruby[0], const [
      Offset(30, 2),
      Offset(50, 2),
      Offset(40, 16),
      Offset(22, 16),
    ]);
    face(_ruby[1], const [
      Offset(50, 2),
      Offset(70, 2),
      Offset(78, 16),
      Offset(40, 16),
    ]);
    face(_ruby[0], const [Offset(22, 16), Offset(40, 16), tip]);
    face(_ruby[1], const [Offset(40, 16), Offset(60, 16), tip]);
    face(_ruby[2], const [Offset(60, 16), Offset(78, 16), tip]);
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}
