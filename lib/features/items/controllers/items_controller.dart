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
  ItemsController(this._repository, this._settings, {this.asksReview = true})
    : _items = _repository.getAll() {
    _changes = _repository.changes..addListener(_reload);
  }

  final ItemRepository _repository;
  final SettingsRepository _settings;
  late final Listenable _changes;

  /// Dos mais recentes para os mais antigos.
  /// Ao concluir um item, abre o painel "Como foi?". No treino, não.
  final bool asksReview;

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

  /// Muda o status pela lista. Quem usa o atalho demora mais a ver a dica.
  Future<void> setStatusFromList(Item item, ItemStatus status) async {
    await _usedShortcut(_statusHint);
    await setStatus(item, status);
  }

  /// Muda o status pela tela do item. Devolve `true` quando é hora de contar que dá
  /// para mudar pela lista.
  Future<bool> setStatusFromDetails(Item item, ItemStatus status) async {
    if (item.status == status) return false;
    await setStatus(item, status);
    return _isHintTime(_statusHint);
  }

  /// Marca ou desmarca Quero muito com dois toques na lista.
  Future<void> toggleWantedFromList(Item item) async {
    await _usedShortcut(_wantedHint);
    final current = byId(item.id) ?? item;
    await save(current.withWanted(!current.isWanted));
  }

  /// Marca ou desmarca Quero muito pela tela do item. Devolve `true` quando é hora
  /// de contar que dá para fazer isso pela lista.
  Future<bool> setWantedFromDetails(Item item, bool isWanted) async {
    await save(item.withWanted(isWanted));
    return _isHintTime(_wantedHint);
  }

  /// Salva onde a pessoa parou, sem perder o que mudou no item enquanto isso.
  Future<void> setProgress(Item item, String? progress) =>
      save((byId(item.id) ?? item).withProgress(progress));

  static const String _statusHint = 'status';
  static const String _wantedHint = 'wanted';

  /// A dica de um atalho aparece na terceira mudança pela tela do item e volta de
  /// tempos em tempos, porque gesto se esquece.
  static const int _changesBeforeFirstHint = 3;
  static const int _changesBetweenHints = 5;

  Future<bool> _isHintTime(String hint) async {
    final left =
        (_settings.changesUntilHint(hint) ?? _changesBeforeFirstHint) - 1;
    await _settings.saveChangesUntilHint(
      hint,
      left == 0 ? _changesBetweenHints : left,
    );
    return left == 0;
  }

  Future<void> _usedShortcut(String hint) =>
      _settings.saveChangesUntilHint(hint, _changesBetweenHints);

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
