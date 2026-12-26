import 'package:flutter/foundation.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/storage/image_storage.dart';

/// Coleções do usuário, sempre em dia com o que está salvo.
class CollectionsController extends ChangeNotifier {
  CollectionsController(
    this._collections,
    this._items, [
    this._usage = const NoUsageLog(),
  ]) {
    _changes = Listenable.merge([_collections.changes, _items.changes])
      ..addListener(_reload);
    _load();
  }

  final CollectionRepository _collections;
  final ItemRepository _items;
  final UsageLog _usage;
  late final Listenable _changes;

  /// Das mais recentes para as mais antigas.
  List<CollectionSummary> get summaries => _summaries;
  List<CollectionSummary> _summaries = const [];

  CollectionSummary? byId(String id) {
    for (final summary in _summaries) {
      if (summary.collection.id == id) return summary;
    }
    return null;
  }

  /// As coleções em que o item está.
  List<CollectionSummary> of(Item item) => [
    for (final summary in _summaries)
      if (item.collectionIds.contains(summary.collection.id)) summary,
  ];

  Future<void> save(ItemCollection collection) {
    if (byId(collection.id) == null) {
      _usage.log(UsageEvent.collectionCreated, {
        'cover': collection.cover != null,
      });
    }
    return _collections.save(collection);
  }

  /// Troca a capa e salva. Com `null`, remove.
  Future<void> setCover(ItemCollection collection, Photo? photo) => save(
    collection.withCover(
      photo == null ? null : ImageStorage.instance.saveFromGallery(photo),
    ),
  );

  Future<void> addItems(ItemCollection collection, Iterable<Item> items) async {
    _usage.log(UsageEvent.collectionItemsAdded, {'item_count': items.length});
    for (final item in items) {
      await _items.save(
        item.withCollections({...item.collectionIds, collection.id}),
      );
    }
  }

  /// Um item sem categoria precisa continuar em alguma coleção. Se esta for a
  /// única, informe a categoria para onde ele vai em [categoryId].
  Future<void> removeItem(
    ItemCollection collection,
    Item item, {
    String? categoryId,
  }) {
    final moved = categoryId == null ? item : item.withCategory(categoryId);
    return _items.save(moved.withoutCollection(collection.id));
  }

  /// Exclui a coleção e os itens que só existem nela. Os outros continuam.
  Future<void> delete(CollectionSummary summary) async {
    final id = summary.collection.id;
    await _items.deleteAll(summary.onlyHere);
    for (final item in summary.items) {
      if (!item.isOnlyInOneCollection) {
        await _items.save(item.withoutCollection(id));
      }
    }
    await _collections.deleteAll([summary.collection]);
    _usage.log(UsageEvent.collectionDeleted, {
      'item_count': UsageLog.rangeOf(summary.items.length),
    });
  }

  void _reload() {
    _load();
    notifyListeners();
  }

  void _load() {
    final items = ItemOrder.status.sort(_items.getAll());
    _summaries = [
      for (final collection in _collections.getAll())
        CollectionSummary(
          collection: collection,
          items: [
            for (final item in items)
              if (item.collectionIds.contains(collection.id)) item,
          ],
        ),
    ];
  }

  @override
  void dispose() {
    _changes.removeListener(_reload);
    super.dispose();
  }
}
