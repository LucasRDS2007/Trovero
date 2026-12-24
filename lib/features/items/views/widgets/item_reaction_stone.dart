import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/shared/theme/app_colors.dart';

/// Pedra grande do painel "Como foi?". Muda de forma com a reação, e escolher a
/// Joia rara solta raios e brilhos. Sem reação, é uma rocha apagada.
class ItemReactionStone extends StatefulWidget {
  const ItemReactionStone({
    super.key,
    required this.reaction,
    required this.color,
    required this.ink,
  });

  final ItemReaction? reaction;

  /// Cor da pedra (ver `CategoryColor.gemOf`).
  final Color color;
  final Color ink;

  @override
  State<ItemReactionStone> createState() => _ItemReactionStoneState();
}

class _ItemReactionStoneState extends State<ItemReactionStone>
    with SingleTickerProviderStateMixin {
  static const double _size = 128;

  /// Parada no fim, quando não há mais nada para mostrar.
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
    value: 1,
  );

  bool get _isStill => MediaQuery.disableAnimationsOf(context);

  @override
  void didUpdateWidget(ItemReactionStone old) {
    super.didUpdateWidget(old);
    if (old.reaction == widget.reaction) return;
    widget.reaction == ItemReaction.loved && !_isStill
        ? _burst.forward(from: 0)
        : _burst.value = 1;
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // No escuro, a cor pura quase some no painel.
    final light = Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(widget.color, AppColors.dark.textPrimary, .5)!
        : widget.color;

    return AnimatedBuilder(
      animation: _burst,
      builder: (context, stone) => CustomPaint(
        painter: _BurstPainter(_burst.value, light),
        child: Transform.scale(
          // A joia cresce e assenta no primeiro terço.
          scale: 1 + .22 * math.sin(math.pi * math.min(1, _burst.value * 3)),
          child: stone,
        ),
      ),
      // Sem a pedra anterior por perto, uma nunca fica em cima da outra.
      child: TweenAnimationBuilder(
        key: ValueKey(widget.reaction),
        tween: Tween<double>(begin: .8, end: 1),
        duration: _isStill ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: _stone(),
      ),
    );
  }

  Widget _stone() {
    final reaction = widget.reaction;
    if (reaction == null) {
      return Opacity(
        opacity: .3,
        child: ItemReactionIcon(
          reaction: ItemReaction.hated,
          color: widget.ink,
          size: _size,
        ),
      );
    }
    return ItemReactionIcon(
      reaction: reaction,
      color: widget.color,
      size: _size,
      isVivid: true,
    );
  }
}

/// Raios de luz atrás da pedra e brilhos que voam para longe dela.
class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.progress, this.color);

  /// De 0 a 1. No fim, não há mais nada para desenhar.
  final double progress;
  final Color color;

  static const int _rays = 12;
  static const int _sparkles = 18;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress >= 1) return;
    canvas.translate(size.width / 2, size.height / 2);
    _paintRays(canvas, size.width);
    _paintSparkles(canvas, size.width);
  }

  void _paintRays(Canvas canvas, double width) {
    final reach = width * 1.5 * Curves.easeOutCubic.transform(progress);
    if (reach == 0) return;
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
  bool shouldRepaint(_BurstPainter old) =>
      old.progress != progress || old.color != color;
}
