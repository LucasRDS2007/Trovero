import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_status_area.dart';
import 'package:trovero/features/items/views/widgets/item_taps.dart';
import 'package:trovero/features/tutorial/models/app_tip.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';

/// Uma lista de itens de treino, para tentar o gesto. Fica dentro de um
/// `TutorialSandbox`, que descarta tudo ao sair.
class TipPractice extends StatefulWidget {
  const TipPractice({super.key, required this.tip});

  final AppTip tip;

  @override
  State<TipPractice> createState() => _TipPracticeState();
}

class _TipPracticeState extends State<TipPractice> {
  bool _hasItems = false;
  String? _tappedId;
  final Stopwatch _sinceTap = Stopwatch();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasItems) return;
    _hasItems = true;
    unawaited(_addItems(context.l10n));
  }

  Future<void> _addItems(AppLocalizations l10n) async {
    final items = context.read<ItemRepository>();
    final category = Category.create(
      name: l10n.tipExampleCategory,
      iconKey: 'movie',
      colorKey: widget.tip.color.name,
    );
    await context.read<CategoryRepository>().save(category);
    for (final name in [l10n.tipExampleItem, l10n.tipExampleOtherItem]) {
      await items.save(Item.create(name: name, categoryId: category.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = context
        .watch<CategoriesController>()
        .summaries
        .firstOrNull;
    final items = category?.itemsIn(ItemOrder.status) ?? const <Item>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.md,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.tipPractice,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        AppBandList(
          bandHeight: ItemBandContent.bandHeightOf(context),
          bands: [
            for (final (index, item) in items.indexed)
              _band(context, item, index),
          ],
        ),
      ],
    );
  }

  AppBandData _band(BuildContext context, Item item, int index) {
    final color = widget.tip.color;
    final tint = color.tint(context, index);
    return AppBandData(
      id: item.id,
      wrap: (band) => ItemStatusArea(
        item: item,
        // O painel mostraria o item fora do treino.
        asksReview: false,
        child: band,
      ),
      color: tint.base,
      facetColor: tint.facet,
      onTap: () => _tap(context, item),
      child: ItemBandContent(item: item, ink: color.inkOnPage(context)),
    );
  }

  /// Como na lista, dois toques marcam. Um só não abre nada aqui.
  void _tap(BuildContext context, Item item) {
    final isSecondTap =
        _tappedId == item.id && _sinceTap.elapsed < ItemTaps.doubleTapWindow;
    _tappedId = isSecondTap ? null : item.id;
    _sinceTap
      ..reset()
      ..start();
    if (!isSecondTap || item.status != ItemStatus.onList) return;
    HapticFeedback.mediumImpact();
    context.read<ItemsController>().toggleWantedFromList(item);
  }
}
