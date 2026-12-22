import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_status.dart';

/// Pedra que mostra o status: vazia (Na lista), pela metade (Curtindo) ou cheia
/// (Concluído).
class ItemStatusIcon extends StatelessWidget {
  const ItemStatusIcon({
    super.key,
    required this.status,
    required this.color,
    this.size = 18,
  });

  final ItemStatus status;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _StatusPainter(status, color),
    );
  }
}

class _StatusPainter extends CustomPainter {
  const _StatusPainter(this.status, this.color);

  /// Lado do quadro em que os pontos abaixo foram desenhados.
  static const double _artboard = 18;

  static const List<Offset> _outline = [
    Offset(5, 2.5),
    Offset(13, 2.5),
    Offset(16.5, 7),
    Offset(9, 16),
    Offset(1.5, 7),
  ];
  static const List<Offset> _lowerHalf = [
    Offset(1.5, 7),
    Offset(16.5, 7),
    Offset(9, 16),
  ];

  final ItemStatus status;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _artboard);
    final outline = Path()..addPolygon(_outline, true);

    if (status == ItemStatus.done) {
      canvas.drawPath(outline, Paint()..color = color);
    } else if (status == ItemStatus.enjoying) {
      canvas.drawPath(
        Path()..addPolygon(_lowerHalf, true),
        Paint()..color = color,
      );
    }
    canvas.drawPath(
      outline,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_StatusPainter old) =>
      old.status != status || old.color != color;
}
