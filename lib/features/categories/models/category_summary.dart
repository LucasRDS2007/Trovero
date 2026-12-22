import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_status.dart';

/// Uma categoria com os itens dela, para mostrar na lista.
class CategorySummary {
  const CategorySummary({required this.category, required this.items});

  final Category category;
  final List<Item> items;

  /// Os itens na ordem escolhida.
  List<Item> itemsIn(ItemOrder order) => order.sort(items);

  /// `Nenhum item`, `1 item`, `4 itens`.
  String get countLabel => switch (items.length) {
    0 => 'Nenhum item',
    1 => '1 item',
    final count => '$count itens',
  };

  /// Quantidade e o que mais interessa agora: o item que a pessoa está
  /// curtindo ou quantos ainda estão na lista.
  String get description {
    if (items.isEmpty) return countLabel;

    for (final item in items) {
      if (item.status == ItemStatus.enjoying) {
        return '$countLabel, ${_inSentence(ItemStatus.enjoying)} ${item.name}';
      }
    }

    final onList = items
        .where((item) => item.status == ItemStatus.onList)
        .length;
    final status = onList == 0 ? ItemStatus.done : ItemStatus.onList;
    if (items.length == 1) return '$countLabel, ${_inSentence(status)}';
    final amount = switch (onList) {
      0 => 'tudo',
      _ when onList == items.length => 'todos',
      _ => '$onList',
    };
    // Um nome criado pela pessoa pode não combinar com a frase: "2 quero ler".
    return category.statusNames == null
        ? '$countLabel, $amount ${_inSentence(status)}'
        : '$countLabel, $amount em "${status.nameIn(category.statusNames)}"';
  }

  /// O nome do status para o meio de uma frase, com a inicial minúscula.
  String _inSentence(ItemStatus status) {
    final name = status.nameIn(category.statusNames);
    return name[0].toLowerCase() + name.substring(1);
  }
}
