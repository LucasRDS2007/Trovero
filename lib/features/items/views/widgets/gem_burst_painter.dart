import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';

/// Raios de luz que se abrem do centro e brilhos que voam para longe dele, para os
/// momentos especiais.
class GemBurstPainter extends CustomPainter {
  const GemBurstPainter(
    this.progress,
    this.color, {
    this.hasRays = true,
    this.hasSparkles = true,
  });

  /// De 0 a 1. No fim, não há mais nada para desenhar.
  final double progress;
  final Color color;
  final bool hasRays;
  final bool hasSparkles;

  static const int _rays = 12;
  static const int _sparkles = 18;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    canvas.translate(size.width / 2, size.height / 2);
    if (hasRays) _paintRays(canvas, size.width);
    if (hasSparkles) _paintSparkles(canvas, size.width);
  }

  void _paintRays(Canvas canvas, double width) {
    final reach = width * 1.5 * Curves.easeOutCubic.transform(progress);
    // Acendem rápido e apagam devagar.
    final glow = progress < .2 ? progress / .2 : (1 - progress) / .8;
    final light = Rect.fromCircle(center: Offset.zero, radius: reach);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: .65 * glow),
          color.withValues(alpha: 0),
        ],
      ).createShader(light);

    for (var index = 0; index < _rays; index++) {
      final angle = 2 * math.pi * index / _rays + progress * .5;
      // Alternados em largura, como cortes de uma pedra.
      final half = index.isEven ? .13 : .07;
      canvas.drawPath(
        Path()..addPolygon([
          Offset.zero,
          Offset.fromDirection(angle - half, reach),
          Offset.fromDirection(angle + half, reach),
        ], true),
        paint,
      );
    }
  }

  void _paintSparkles(Canvas canvas, double width) {
    final flight = Curves.easeOutCubic.transform(progress);
    final paint = Paint()
      ..color = color.withValues(
        alpha: progress < .5 ? 1 : (1 - progress) / .5,
      );
    for (var index = 0; index < _sparkles; index++) {
      // Três distâncias e tamanhos, para não formarem um círculo.
      final ring = index % 3;
      final angle = 2 * math.pi * index / _sparkles + ring * .15;
      canvas.drawPath(
        ItemReactionIcon.sparkle(
          Offset.fromDirection(
            angle,
            width * (.3 + flight * (.45 + ring * .22)),
          ),
          const [17.0, 12.0, 8.0][ring] * (1 - progress * .5),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(GemBurstPainter old) =>
      old.progress != progress || old.color != color;
}
