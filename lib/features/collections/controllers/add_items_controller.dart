import 'package:flutter/widgets.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/shared/utils.dart';

/// Escolha de itens já cadastrados para entrar em uma coleção.
class AddItemsController extends ChangeNotifier {
  AddItemsController(this._collections, this._items, this.collection) {
    query.addListener(notifyListeners);
    _items.addListener(notifyListeners);
  }

  final CollectionsController _collections;
  final ItemsController _items;
  final ItemCollection collection;

  final TextEditingController query = TextEditingController();
  final Set<String> _selectedIds = {};
  bool _isSaving = false;

  /// Os que ainda não estão na coleção.
  List<Item> get _available => [
    for (final item in _items.items)
      if (!item.collectionIds.contains(collection.id)) item,
  ];

  List<Item> get _selected =>
      _available.where((item) => _selectedIds.contains(item.id)).toList();

  bool get hasAvailable => _available.isNotEmpty;

  List<Item> get results => Utils.buscar(
    _available,
    query.text,
    nome: (item) => item.name,
    descricao: (item) => item.description,
  );

  int get selectedCount => _selected.length;

  bool isSelected(Item item) => _selectedIds.contains(item.id);

  void toggle(Item item) {
    if (!_selectedIds.remove(item.id)) _selectedIds.add(item.id);
    notifyListeners();
  }

  /// Adiciona os escolhidos. Retorna `true` se deu certo.
  Future<bool> save() async {
    if (_isSaving || selectedCount == 0) return false;
    _isSaving = true;
    try {
      await _collections.addItems(collection, _selected);
      return true;
    } finally {
      _isSaving = false;
    }
  }

  @override
  void dispose() {
    _items.removeListener(notifyListeners);
    query.dispose();
    super.dispose();
  }
}
