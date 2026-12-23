import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/sync_record.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_repository.dart';

/// Repositório de registros com uma foto. Apaga as que deixam de ser usadas.
abstract class LocalPhotoRepository<T extends SyncRecord<T>>
    extends LocalRepository<T> {
  LocalPhotoRepository(super.box, super.fromMap);

  ImageRef? imageOf(T record);

  T withoutImage(T record);

  @override
  Future<void> save(T record) async {
    final saved = byId(record.id);
    final previous = saved == null ? null : imageOf(saved);
    await super.save(record);
    if (previous?.fileName != imageOf(record)?.fileName) {
      ImageStorage.instance.delete(previous);
    }
  }

  @override
  Future<void> saveFromCloud(Iterable<T> records) async {
    final previous = {
      for (final record in records) ?byId(record.id),
    }.map(imageOf).toList();
    await super.saveFromCloud(records);
    final inUse = {for (final record in getAll()) ?imageOf(record)?.fileName};
    for (final image in previous) {
      if (!inUse.contains(image?.fileName)) ImageStorage.instance.delete(image);
    }
  }

  @override
  Future<void> deleteAll(Iterable<T> records) async {
    // Sem a foto, o registro não aponta para um arquivo que não existe mais.
    final all = records.toList();
    await super.deleteAll(all.map(withoutImage));
    for (final record in all) {
      ImageStorage.instance.delete(imageOf(record));
    }
  }
}
