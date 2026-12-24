import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/l10n/l10n.dart';

/// Uma categoria com os itens dela, para mostrar na lista.
class CategorySummary {
  const CategorySummary({required this.category, required this.items});

  final Category category;
  final List<Item> items;

  /// Os itens na ordem escolhida.
  List<Item> itemsIn(ItemOrder order) => order.sort(items);

  /// Quantidade e o que mais interessa agora: o item que a pessoa está
  /// curtindo ou quantos ainda estão na lista.
  String descriptionIn(AppLocalizations l10n) {
    final count = items.length;
    if (count == 0) return l10n.itemCount(count);

    for (final item in items) {
      if (item.status == ItemStatus.enjoying) {
        final custom = _customName(ItemStatus.enjoying);
        return custom == null
            ? l10n.summaryEnjoying(count, item.name)
            : l10n.summaryCustomEnjoying(count, _inSentence(custom), item.name);
      }
    }

    final onList = items
        .where((item) => item.status == ItemStatus.onList)
        .length;
    // Um nome criado pela pessoa pode não combinar com a frase: "2 quero ler".
    final custom = _customName(
      onList == 0 ? ItemStatus.done : ItemStatus.onList,
    );
    if (custom != null && count == 1) {
      return l10n.summaryCustomSingle(_inSentence(custom));
    }
    if (onList == 0) {
      return custom == null
          ? l10n.summaryAllDone(count)
          : l10n.summaryCustomAllDone(count, custom);
    }
    if (onList == count) {
      return custom == null
          ? l10n.summaryAllOnList(count)
          : l10n.summaryCustomAllOnList(count, custom);
    }
    return custom == null
        ? l10n.summarySomeOnList(count, onList)
        : l10n.summaryCustomSomeOnList(count, onList, custom);
  }

  String? _customName(ItemStatus status) =>
      status.customNameIn(category.statusNames);

  /// Para o meio de uma frase, com a inicial minúscula.
  static String _inSentence(String name) =>
      name[0].toLowerCase() + name.substring(1);
}
