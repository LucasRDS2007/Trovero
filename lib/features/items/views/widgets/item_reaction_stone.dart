import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/views/widgets/gem_burst_painter.dart';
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
        painter: GemBurstPainter(_burst.value, light),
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
