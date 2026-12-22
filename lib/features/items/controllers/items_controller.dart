import 'package:flutter/foundation.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

/// Itens do usuário, sempre em dia com o que está salvo.
class ItemsController extends ChangeNotifier {
  ItemsController(this._repository, this._settings)
    : _items = _repository.getAll() {
    _changes = _repository.changes..addListener(_reload);
  }

  final ItemRepository _repository;
  final SettingsRepository _settings;
  late final Listenable _changes;

  /// Dos mais recentes para os mais antigos.
  List<Item> get items => _items;
  List<Item> _items;

  Item? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> save(Item item) => _repository.save(item);

  Future<void> setStatus(Item item, ItemStatus status) async {
    if (item.status != status) await save(item.withStatus(status));
  }

  /// Troca a foto do item e salva. Com `null`, remove.
  Future<void> setPhoto(Item item, Photo? photo) => save(
    item.withImage(
      photo == null ? null : ImageStorage.instance.saveFromGallery(photo),
    ),
  );

  Future<void> delete(Item item) => _repository.deleteAll([item]);

  /// Ordem escolhida para os itens de uma categoria. O padrão é por status.
  ItemOrder orderOf(String categoryId) {
    final saved = _settings.itemOrderOf(categoryId);
    return ItemOrder.values.firstWhere(
      (order) => order.name == saved,
      orElse: () => ItemOrder.status,
    );
  }

  Future<void> setOrder(String categoryId, ItemOrder order) async {
    await _settings.saveItemOrder(categoryId, order.name);
    notifyListeners();
  }

  void _reload() {
    _items = _repository.getAll();
    notifyListeners();
  }

  @override
  void dispose() {
    _changes.removeListener(_reload);
    super.dispose();
  }
}
