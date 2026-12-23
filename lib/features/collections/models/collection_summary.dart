import 'dart:math' as math;

import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/utils.dart';

/// Uma coleção com os itens dela.
class CollectionSummary {
  const CollectionSummary({required this.collection, required this.items});

  final ItemCollection collection;

  /// Na mesma ordem padrão das categorias, por status.
  final List<Item> items;

  static const int _maxColors = 3;

  String get countLabel => Utils.contarItens(items.length);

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
  String get deleteMessage {
    final deleted = onlyHere;
    final kept = items.where((item) => !item.isOnlyInOneCollection).toList();
    final where = kept.any((item) => item.categoryId == null)
        ? 'no app'
        : kept.length == 1
        ? 'na categoria dele'
        : 'nas categorias deles';

    return [
      if (deleted.length == 1)
        '“${deleted.single.name}” só existe aqui e será excluído junto.'
      else if (deleted.length > 1)
        '${deleted.length} itens só existem aqui e serão excluídos junto.',
      if (kept.length == 1)
        deleted.isEmpty
            ? 'O item dela continua $where.'
            : 'O outro item continua $where.'
      else if (kept.length > 1)
        deleted.isEmpty
            ? 'Os ${kept.length} itens dela continuam $where.'
            : 'Os outros ${kept.length} itens continuam $where.',
      'Não dá para desfazer.',
    ].join(' ');
  }
}
