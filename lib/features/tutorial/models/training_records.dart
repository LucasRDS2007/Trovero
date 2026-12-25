import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/shared/models/sync_record.dart';
import 'package:trovero/shared/storage/local_repository.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// O que a pessoa criou no treino: vai para a conta ou é descartado ao sair.
class TrainingRecords {
  TrainingRecords(this._storage);

  final LocalStorage _storage;
  bool _isKept = false;

  /// Copia tudo para a conta. As fotos já estão na pasta do app.
  Future<void> keep() async {
    if (_isKept) return;
    _isKept = true;
    await _copy(CategoryRepository(_storage), CategoryRepository());
    await _copy(CollectionRepository(_storage), CollectionRepository());
    await _copy(ItemRepository(_storage), ItemRepository());
  }

  Future<void> _copy<T extends SyncRecord<T>>(
    LocalRepository<T> training,
    LocalRepository<T> account,
  ) async {
    for (final record in training.getAll()) {
      await account.save(record);
    }
  }

  Future<void> discard() async {
    if (!_isKept) {
      // As fotos escolhidas no treino são arquivos de verdade.
      final items = ItemRepository(_storage);
      await items.deleteAll(items.getAll());
      final collections = CollectionRepository(_storage);
      await collections.deleteAll(collections.getAll());
    }
    await _storage.close();
  }
}
