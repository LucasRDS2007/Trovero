import 'package:flutter/foundation.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_review.dart';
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

  /// Muda o status pela lista. Quem já conhece o atalho não precisa da dica.
  Future<void> setStatusFromList(Item item, ItemStatus status) async {
    await _settings.saveStatusChangesInDetails(_changesBeforeHint);
    await setStatus(item, status);
  }

  /// Muda o status pela tela do item. Devolve `true` uma única vez, quando é hora
  /// de contar que dá para mudar pela lista.
  Future<bool> setStatusFromDetails(Item item, ItemStatus status) async {
    if (item.status == status) return false;
    await setStatus(item, status);

    final changes = _settings.statusChangesInDetails;
    if (changes >= _changesBeforeHint) return false;
    await _settings.saveStatusChangesInDetails(changes + 1);
    return changes + 1 == _changesBeforeHint;
  }

  static const int _changesBeforeHint = 3;

  /// Salva como foi um item concluído, sem perder o que mudou nele enquanto isso.
  Future<void> setReview(Item item, ItemReview review) =>
      save((byId(item.id) ?? item).withReview(review));

  /// Troca a foto do item e salva. Com `null`, remove.
  Future<void> setPhoto(Item item, Photo? photo) => save(
    item.withImage(
      photo == null ? null : ImageStorage.instance.saveFromGallery(photo),
    ),
  );

  /// Exclui e devolve como desfazer. A foto fica na memória até lá.
  Future<AsyncCallback> delete(Item item) async {
    final photo = item.photo?.file;
    final bytes = photo != null && photo.existsSync()
        ? photo.readAsBytesSync()
        : null;
    await _repository.deleteAll([item]);

    return () async {
      if (!await _repository.restore(item) || bytes == null) return;
      ImageStorage.instance.saveBytes(item.image!.fileName!, bytes);
    };
  }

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
