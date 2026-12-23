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

  String? get collectionId => _collectionId;
  String? _collectionId;

  bool get hasItems => _items.items.isNotEmpty;

  /// Os itens dos filtros escolhidos que combinam com a busca.
  List<Item> get results => Utils.buscar(
    _items.items.where(
      (item) =>
          (_status == null || item.status == _status) &&
          (_categoryId == null || item.categoryId == _categoryId) &&
          (_collectionId == null || item.collectionIds.contains(_collectionId)),
    ),
    query.text,
    nome: (item) => item.name,
    descricao: (item) => item.description,
  );

  /// Tocar de novo no mesmo filtro tira ele.
  void toggleStatus(ItemStatus status) {
    _status = _status == status ? null : status;
    notifyListeners();
  }

  void toggleCategory(String id) {
    _categoryId = _categoryId == id ? null : id;
    notifyListeners();
  }

  void toggleCollection(String id) {
    _collectionId = _collectionId == id ? null : id;
    notifyListeners();
  }

  @override
  void dispose() {
    _items.removeListener(notifyListeners);
    query.dispose();
    super.dispose();
  }
}
