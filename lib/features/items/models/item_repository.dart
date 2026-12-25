import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/storage/local_photo_repository.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Acesso aos itens salvos.
class ItemRepository extends LocalPhotoRepository<Item> {
  ItemRepository([LocalStorage? storage])
    : super((storage ?? LocalStorage.instance).items, Item.fromMap);

  @override
  ImageRef? imageOf(Item record) => record.image;

  @override
  Item withoutImage(Item record) => record.withImage(null);
}
