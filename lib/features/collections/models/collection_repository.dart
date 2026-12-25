import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/storage/local_photo_repository.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Acesso às coleções salvas.
class CollectionRepository extends LocalPhotoRepository<ItemCollection> {
  CollectionRepository([LocalStorage? storage])
    : super(
        (storage ?? LocalStorage.instance).collections,
        ItemCollection.fromMap,
      );

  @override
  ImageRef? imageOf(ItemCollection record) => record.cover;

  @override
  ItemCollection withoutImage(ItemCollection record) => record.withCover(null);
}
