import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/utils.dart';

/// Ordem dos itens em uma categoria. Os nomes dos valores são salvos: não
/// renomeie nem remova.
enum ItemOrder {
  /// O que a pessoa está curtindo, depois o que está na lista e, por fim, os
  /// concluídos.
  status,
  recent,
  name;

  /// [items] deve vir dos mais recentes para os mais antigos.
  List<Item> sort(List<Item> items) => switch (this) {
    status => [
      for (final status in const [
        ItemStatus.enjoying,
        ItemStatus.onList,
        ItemStatus.done,
      ])
        ...items.where((item) => item.status == status),
    ],
    recent => items,
    name =>
      [...items]..sort(
        (a, b) => Utils.semAcentos(a.name).compareTo(Utils.semAcentos(b.name)),
      ),
  };
}
