import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_repository.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Acesso aos itens salvos. Também apaga as fotos que deixam de ser usadas.
class ItemRepository extends LocalRepository<Item> {
  ItemRepository() : super(LocalStorage.instance.items, Item.fromMap);

  @override
  Future<void> save(Item record) async {
    final previous = byId(record.id)?.image;
    await super.save(record);
    if (previous?.fileName != record.image?.fileName) {
      ImageStorage.instance.delete(previous);
    }
  }

  @override
  Future<void> deleteAll(Iterable<Item> records) async {
    // Sem a foto, o registro não aponta para um arquivo que não existe mais.
    final items = records.toList();
    await super.deleteAll([for (final item in items) item.withImage(null)]);
    for (final item in items) {
      ImageStorage.instance.delete(item.image);
    }
  }
}
