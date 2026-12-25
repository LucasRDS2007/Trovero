import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_progress_sheet.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Onde parei, nos detalhes de um item em andamento. Tocar abre o painel para mudar.
class ItemProgressSection extends StatelessWidget {
  const ItemProgressSection({super.key, required this.item, required this.ink});

  final Item item;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;
    final progress = item.progress;
    final title = texts.titleSmall!.copyWith(
      fontWeight: FontWeight.w600,
      color: ink,
    );

    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: () => ItemProgressSheet.show(context, item),
        borderRadius: BorderRadius.circular(AppSizes.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Row(
            spacing: AppSizes.md,
            children: [
              Icon(LucideIcons.circlePlay, color: ink),
              Expanded(
                child: progress == null
                    ? Text(context.l10n.addProgress, style: title)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.l10n.progress, style: title),
                          Text(
                            progress,
                            style: texts.headlineSmall!.copyWith(color: ink),
                          ),
                        ],
                      ),
              ),
              Icon(LucideIcons.pencil, size: 20, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}
