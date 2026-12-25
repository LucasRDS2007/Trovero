import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/utils.dart';

/// Ordem dos itens em uma categoria. Os nomes dos valores são salvos: não
/// renomeie nem remova.
enum ItemOrder {
  /// O que a pessoa está curtindo, depois o que está na lista, com os Quero muito
  /// na frente, e, por fim, os concluídos.
  status,
  recent,
  name,

  /// Da Joia rara ao Detestei. Os sem reação ficam no fim, por status.
  reaction;

  /// [items] deve vir dos mais recentes para os mais antigos.
  List<Item> sort(List<Item> items) => switch (this) {
    status => [
      for (final status in const [
        ItemStatus.enjoying,
        ItemStatus.onList,
        ItemStatus.done,
      ]) ...[
        for (final isWanted in const [true, false])
          ...items.where(
            (item) => item.status == status && item.isMostWanted == isWanted,
          ),
      ],
    ],
    reaction => [
      for (final reaction in ItemReaction.values.reversed)
        ...items.where((item) => item.reaction == reaction),
      ...status.sort(items).where((item) => item.reaction == null),
    ],
    recent => items,
    name =>
      [...items]..sort(
        (a, b) => Utils.semAcentos(a.name).compareTo(Utils.semAcentos(b.name)),
      ),
  };
}
