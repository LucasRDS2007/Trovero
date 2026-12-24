import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/controllers/item_review_controller.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_review.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_picker.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_stone.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';

import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Painel "Como foi?" de um item concluído: uma faixa na cor da categoria, com a
/// pedra que a pessoa lapida até a reação certa. Fechar sem salvar não muda nada:
/// o item continua concluído.
class ItemReviewSheet extends StatelessWidget {
  const ItemReviewSheet._(this._item);

  final Item _item;

  static Future<void> show(BuildContext context, Item item) =>
      showModalBottomSheet(
        context: context,
        // O fundo é a própria faixa, com o topo inclinado.
        backgroundColor: Colors.transparent,
        elevation: 0,
        barrierColor: AppColors.of(context).scrim,
        barrierLabel: context.l10n.close,
        isScrollControlled: true,
        useSafeArea: true,
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: ChangeNotifierProvider(
              create: (context) =>
                  ItemReviewController(context.read<ItemsController>(), item),
              child: ItemReviewSheet._(item),
            ),
          ),
        ),
      );

  Future<void> _save(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<ItemReviewController>().save();
    navigator.pop();
  }

  Future<void> _pickDate(BuildContext context) async {
    final controller = context.read<ItemReviewController>();
    final today = ItemReview.today;
    final date = await showDatePicker(
      context: context,
      initialDate: controller.doneOn ?? today,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: context.l10n.doneOnQuestion,
    );
    if (date != null && context.mounted) controller.selectDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ItemReviewController>();
    final category = context
        .watch<CategoriesController>()
        .byId(_item.categoryId)
        ?.category;
    final color = CategoryColor.ofCategory(category?.colorKey);
    final band = CategoryColor.panelOf(context, color);
    final ink = band.ink;
    final texts = Theme.of(context).textTheme;

    return AppBand(
      color: band.base,
      facetColor: band.facet,
      index: 1,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.md,
          children: [
            // Longe da borda inclinada, que desce para a direita.
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      context.l10n.reviewTitle,
                      style: texts.headlineSmall!.copyWith(color: ink),
                    ),
                  ),
                  Text(
                    _item.name,
                    style: texts.titleSmall!.copyWith(color: ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Center(
              child: ItemReactionStone(
                reaction: controller.reaction,
                color: CategoryColor.gemOf(context, color),
                ink: ink,
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                controller.reaction?.labelIn(context.l10n) ??
                    context.l10n.reviewPrompt,
                textAlign: TextAlign.center,
                style: controller.reaction == null
                    ? texts.titleMedium!.copyWith(color: ink)
                    : texts.headlineSmall!.copyWith(color: ink),
              ),
            ),
            ItemReactionPicker(
              selected: controller.reaction,
              onSelected: controller.selectReaction,
              ink: ink,
              background: band.base,
            ),
            AppTextField(
              label: context.l10n.commentOptional,
              hint: context.l10n.commentHint,
              controller: controller.comment,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              ink: ink,
            ),
            _date(
              context,
              controller,
              ink,
              ItemStatus.done.nameIn(context.l10n, category?.statusNames),
            ),
            AppButton(
              label: context.l10n.save,
              color: ink,
              onColor: band.base,
              onPressed: () => _save(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _date(
    BuildContext context,
    ItemReviewController controller,
    Color ink,
    String doneName,
  ) {
    final date = controller.doneOn;
    final style = TextButton.styleFrom(
      foregroundColor: ink,
      minimumSize: const Size(0, AppSizes.touchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
      textStyle: Theme.of(
        context,
      ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
    );

    return Row(
      children: [
        Flexible(
          child: TextButton.icon(
            onPressed: () => _pickDate(context),
            style: style,
            icon: const Icon(LucideIcons.calendar, size: 18),
            label: Text(
              date == null
                  ? context.l10n.addDate
                  : context.l10n.doneOn(doneName, date),
            ),
          ),
        ),
        if (date != null)
          IconButton(
            tooltip: context.l10n.removeDate,
            onPressed: () => controller.selectDate(null),
            icon: Icon(LucideIcons.x, size: 18, color: ink),
          ),
      ],
    );
  }
}
