import 'dart:math' as math;

import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// Uma coleção com os itens dela.
class CollectionSummary {
  const CollectionSummary({required this.collection, required this.items});

  final ItemCollection collection;

  /// Na mesma ordem padrão das categorias, por status.
  final List<Item> items;

  static const int _maxColors = 3;

  /// As cores que mais aparecem nos itens, da principal para as outras. Vazia se
  /// não há itens; `null` é a cor dos que não têm categoria.
  List<CategoryColor?> mainColors(CategoryColor? Function(Item item) colorOf) {
    // No empate, vale a do item mais antigo.
    final oldestFirst = [...items]
      ..sort((a, b) => a.sync.createdAt.compareTo(b.sync.createdAt));
    final amounts = <CategoryColor?, int>{};
    for (final item in oldestFirst) {
      amounts.update(colorOf(item), (n) => n + 1, ifAbsent: () => 1);
    }

    final result = <CategoryColor?>[];
    while (result.length < _maxColors && amounts.isNotEmpty) {
      final most = amounts.values.reduce(math.max);
      final color = amounts.keys.firstWhere((key) => amounts[key] == most);
      amounts.remove(color);
      result.add(color);
    }
    return result;
  }

  /// Itens que são excluídos junto com a coleção: sem categoria e em nenhuma
  /// outra.
  List<Item> get onlyHere =>
      items.where((item) => item.isOnlyInOneCollection).toList();

  /// O que acontece com os itens se a coleção for excluída.
  String deleteMessageIn(AppLocalizations l10n) {
    final deleted = onlyHere;
    final kept = items.where((item) => !item.isOnlyInOneCollection).toList();
    final hasLoose = kept.any((item) => item.categoryId == null);
    final keptMessage = switch ((others: deleted.isNotEmpty, hasLoose)) {
      (others: false, true) => l10n.collectionKeepsInApp,
      (others: false, false) => l10n.collectionKeepsInCategories,
      (others: true, true) => l10n.collectionKeepsOthersInApp,
      (others: true, false) => l10n.collectionKeepsOthersInCategories,
    };

    return [
      if (deleted.length == 1)
        l10n.collectionDeletesOne(deleted.single.name)
      else if (deleted.length > 1)
        l10n.collectionDeletesMany(deleted.length),
      if (kept.isNotEmpty) keptMessage(kept.length),
      l10n.cannotUndo,
    ].join(' ');
  }
}
