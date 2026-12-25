import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// As cinco pedras, cada uma com quantas vezes foi escolhida no ano.
class JournalReactions extends StatelessWidget {
  const JournalReactions({super.key, required this.year, required this.color});

  final JournalYear year;
  final CategoryColor? color;

  static const double _stoneSize = 46;

  /// As que não foram escolhidas ficam apagadas.
  static const double _unusedOpacity = .3;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final reaction in ItemReaction.values)
            Expanded(child: _stone(context, reaction)),
        ],
      ),
    );
  }

  Widget _stone(BuildContext context, ItemReaction reaction) {
    final texts = Theme.of(context).textTheme;
    final count = year.countOf(reaction);

    return MergeSemantics(
      child: Opacity(
        opacity: count == 0 ? _unusedOpacity : 1,
        child: Column(
          spacing: 2,
          children: [
            ItemReactionIcon(
              reaction: reaction,
              color: CategoryColor.gemOf(context, color),
              size: _stoneSize,
              isVivid: true,
            ),
            Text('$count', style: texts.headlineSmall),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  reaction.labelIn(context.l10n),
                  style: texts.bodySmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
