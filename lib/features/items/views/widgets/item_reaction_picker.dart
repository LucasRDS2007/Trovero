import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/l10n/l10n.dart';

/// As cinco reações em uma faixa de facetas. Arrastar passa por elas; tocar
/// escolhe, e tocar na escolhida tira a reação.
class ItemReactionPicker extends StatelessWidget {
  const ItemReactionPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.ink,
    required this.background,
  });

  final ItemReaction? selected;
  final ValueChanged<ItemReaction?> onSelected;
  final Color ink;

  /// Cor atrás da faixa, usada na pedra sobre a faceta escolhida.
  final Color background;

  static const double _height = 72;
  static const double _icon = 32;

  void _select(ItemReaction? reaction) {
    if (reaction == selected) return;
    reaction == ItemReaction.loved
        ? HapticFeedback.heavyImpact()
        : HapticFeedback.selectionClick();
    onSelected(reaction);
  }

  static ItemReaction _at(double x, double width) {
    final last = ItemReaction.values.length - 1;
    final index = (x / width * ItemReaction.values.length).floor();
    return ItemReaction.values[index.clamp(0, last)];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          excludeFromSemantics: true,
          onTapUp: (details) {
            final tapped = _at(details.localPosition.dx, width);
            _select(tapped == selected ? null : tapped);
          },
          onHorizontalDragStart: (details) =>
              _select(_at(details.localPosition.dx, width)),
          onHorizontalDragUpdate: (details) =>
              _select(_at(details.localPosition.dx, width)),
          child: CustomPaint(
            painter: _FacetsPainter(selected?.index, ink),
            child: SizedBox(
              height: _height,
              child: Row(
                children: [
                  for (final reaction in ItemReaction.values)
                    Expanded(child: _option(context, reaction)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _option(BuildContext context, ItemReaction reaction) {
    final isSelected = reaction == selected;
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: reaction.labelIn(context.l10n),
      onTap: () => _select(isSelected ? null : reaction),
      child: Center(
        child: ItemReactionIcon(
          reaction: reaction,
          color: isSelected ? background : ink,
          size: _icon,
        ),
      ),
    );
  }
}

/// Facetas inclinadas, cada uma um pouco mais forte que a anterior.
class _FacetsPainter extends CustomPainter {
  const _FacetsPainter(this.selected, this.ink);

  final int? selected;
  final Color ink;

  /// Inclinação das divisões e das bordas de cima e de baixo.
  static const double _lean = 14;
  static const double _slant = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final count = ItemReaction.values.length;
    canvas.clipPath(
      Path()..addPolygon([
        const Offset(0, _slant),
        Offset(width, 0),
        Offset(width, height - _slant),
        Offset(0, height),
      ], true),
    );

    // As pontas passam das bordas, para a primeira e a última irem até o fim.
    double edge(int index) => switch (index) {
      0 => -_lean,
      _ when index == count => width + _lean,
      _ => width * index / count,
    };
    for (var index = 0; index < count; index++) {
      final left = edge(index);
      final right = edge(index + 1);
      canvas.drawPath(
        Path()..addPolygon([
          Offset(left + _lean / 2, 0),
          Offset(right + _lean / 2, 0),
          Offset(right - _lean / 2, height),
          Offset(left - _lean / 2, height),
        ], true),
        Paint()
          ..color = index == selected
              ? ink
              : ink.withValues(alpha: .06 + .035 * index),
      );
    }
  }

  @override
  bool shouldRepaint(_FacetsPainter old) =>
      old.selected != selected || old.ink != ink;
}
