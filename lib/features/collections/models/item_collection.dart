import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/models/sync_info.dart';
import 'package:trovero/shared/models/sync_record.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:uuid/uuid.dart';

/// Coleção criada pelo usuário para reunir itens de categorias diferentes.
///
/// Não guarda os itens: cada item guarda os ids das coleções em que está.
class ItemCollection extends SyncRecord<ItemCollection> {
  const ItemCollection({
    required super.id,
    required super.sync,
    required this.name,
    this.description,
    this.cover,
  });

  /// Coleção nova, com id próprio.
  factory ItemCollection.create({required String name, String? description}) =>
      ItemCollection(
        id: const Uuid().v4(),
        sync: SyncInfo.now(),
        name: name.trim(),
        description: _clean(description),
      );

  factory ItemCollection.fromMap(Map<dynamic, dynamic> map) {
    final cover = map['cover'] as Map?;
    return ItemCollection(
      id: map['id'] as String,
      sync: SyncInfo.fromMap(map['sync'] as Map),
      name: map['name'] as String,
      description: map['description'] as String?,
      cover: cover == null ? null : ImageRef.fromMap(cover),
    );
  }

  final String name;
  final String? description;

  /// Sem ela, a capa são as cores das categorias dos itens.
  final ImageRef? cover;

  /// A foto de [cover], quando ela está no aparelho.
  Photo? get photo => ImageStorage.instance.photoOf(cover);

  /// Cópia com os dados do formulário.
  ItemCollection edited({required String name, required String? description}) =>
      ItemCollection(
        id: id,
        sync: sync,
        name: name.trim(),
        description: _clean(description),
        cover: cover,
      );

  ItemCollection withCover(ImageRef? cover) => ItemCollection(
    id: id,
    sync: sync,
    name: name,
    description: description,
    cover: cover,
  );

  /// Texto em branco vale como não preenchido.
  static String? _clean(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  ItemCollection withSync(SyncInfo sync) => ItemCollection(
    id: id,
    sync: sync,
    name: name,
    description: description,
    cover: cover,
  );

  @override
  Map<String, dynamic> toMap() => {
    'id': id,
    'sync': sync.toMap(),
    'name': name,
    'description': description,
    'cover': cover?.toMap(),
  };
}
