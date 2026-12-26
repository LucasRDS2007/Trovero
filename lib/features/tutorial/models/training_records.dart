import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/tutorial/models/tutorial_example.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/models/sync_record.dart';
import 'package:trovero/shared/storage/local_repository.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// O que a pessoa criou no treino: vai para a conta ou é descartado ao sair.
class TrainingRecords {
  TrainingRecords(this._storage);

  final LocalStorage _storage;
  bool _isKept = false;
  final Set<String> _exampleIds = {};

  /// Veio pronto, e não da pessoa. Não vai para a conta.
  bool isExample(SyncRecord<dynamic> record) => _exampleIds.contains(record.id);

  /// Cria categorias de exemplo, uma vez só, ao lado da que a pessoa criou.
  Future<void> addExamples(AppLocalizations l10n, Category created) async {
    if (_exampleIds.isNotEmpty) return;
    final examples = [
      for (final example in TutorialExample.besides(l10n, created))
        example.build(l10n),
    ];
    for (final (:category, :items) in examples) {
      _exampleIds.addAll([category.id, ...items.map((item) => item.id)]);
    }
    for (final (:category, :items) in examples) {
      await CategoryRepository(_storage).save(category);
      for (final item in items) {
        await ItemRepository(_storage).save(item);
      }
    }
  }

  /// Copia para a conta o que a pessoa criou. As fotos já estão na pasta do app.
  Future<void> keep() async {
    if (_isKept) return;
    _isKept = true;
    final items = ItemRepository(
      _storage,
    ).getAll().where((item) => !isExample(item)).toList();
    // Um exemplo só vai junto se a pessoa pôs nele um item dela.
    final usedIds = {for (final item in items) item.categoryId};
    final categories = CategoryRepository(_storage).getAll().where(
      (category) => !isExample(category) || usedIds.contains(category.id),
    );
    await _saveAll(categories, CategoryRepository());
    await _saveAll(
      CollectionRepository(_storage).getAll(),
      CollectionRepository(),
    );
    await _saveAll(items, ItemRepository());
  }

  Future<void> _saveAll<T extends SyncRecord<T>>(
    Iterable<T> records,
    LocalRepository<T> account,
  ) async {
    for (final record in records) {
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
