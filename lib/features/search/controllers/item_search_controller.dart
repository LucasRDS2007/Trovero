import 'package:flutter/widgets.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/utils.dart';

/// Busca e filtros sobre todos os itens.
class ItemSearchController extends ChangeNotifier {
  ItemSearchController(this._items) {
    query.addListener(notifyListeners);
    _items.addListener(notifyListeners);
  }

  final ItemsController _items;
  final TextEditingController query = TextEditingController();

  ItemStatus? get status => _status;
  ItemStatus? _status;

  String? get categoryId => _categoryId;
  String? _categoryId;

  bool get hasItems => _items.items.isNotEmpty;

  /// Itens que têm todas as palavras no nome ou na descrição, sem contar
  /// acentos e maiúsculas. Os achados pelo nome vêm antes; em cada grupo, os
  /// mais recentes primeiro.
  List<Item> get results {
    final words = Utils.semAcentos(
      query.text,
    ).split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    final byName = <Item>[];
    final byDescription = <Item>[];

    for (final item in _items.items) {
      if (_status != null && item.status != _status) continue;
      if (_categoryId != null && item.categoryId != _categoryId) continue;

      final name = Utils.semAcentos(item.name);
      final all = '$name ${Utils.semAcentos(item.description ?? '')}';
      if (words.every(name.contains)) {
        byName.add(item);
      } else if (words.every(all.contains)) {
        byDescription.add(item);
      }
    }
    return [...byName, ...byDescription];
  }

  /// Tocar de novo no mesmo filtro tira ele.
  void toggleStatus(ItemStatus status) {
    _status = _status == status ? null : status;
    notifyListeners();
  }

  void toggleCategory(String id) {
    _categoryId = _categoryId == id ? null : id;
    notifyListeners();
  }

  @override
  void dispose() {
    _items.removeListener(notifyListeners);
    query.dispose();
    super.dispose();
  }
}
