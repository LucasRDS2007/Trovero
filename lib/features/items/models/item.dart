import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/models/sync_info.dart';
import 'package:trovero/shared/models/sync_record.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:uuid/uuid.dart';

/// Um interesse cadastrado: um filme, um livro, um lugar...
class Item extends SyncRecord<Item> {
  const Item({
    required super.id,
    required super.sync,
    required this.name,
    required this.statusId,
    this.categoryId,
    this.description,
    this.notes,
    this.link,
    this.image,
    this.collectionIds = const [],
  }) : assert(
         categoryId != null || collectionIds.length > 0,
         'Só um item de coleção pode não ter categoria.',
       );

  /// Item novo, com id próprio. Começa em Na lista.
  factory Item.create({
    required String name,
    String? categoryId,
    String? statusId,
    String? description,
    String? notes,
    String? link,
    ImageRef? image,
    List<String> collectionIds = const [],
  }) => Item(
    id: const Uuid().v4(),
    sync: SyncInfo.now(),
    name: name.trim(),
    categoryId: categoryId,
    statusId: statusId ?? ItemStatus.onList.id,
    description: _clean(description),
    notes: _clean(notes),
    link: link,
    image: image,
    collectionIds: collectionIds,
  );

  factory Item.fromMap(Map<dynamic, dynamic> map) {
    final image = map['image'] as Map?;
    return Item(
      id: map['id'] as String,
      sync: SyncInfo.fromMap(map['sync'] as Map),
      name: map['name'] as String,
      categoryId: map['categoryId'] as String?,
      statusId: map['statusId'] as String,
      description: map['description'] as String?,
      notes: map['notes'] as String?,
      link: map['link'] as String?,
      image: image == null ? null : ImageRef.fromMap(image),
      collectionIds: (map['collectionIds'] as List).cast<String>(),
    );
  }

  final String name;

  /// `null` só em item criado para uma coleção ("Só nesta coleção").
  final String? categoryId;

  /// Id de um [ItemStatus].
  final String statusId;
  final String? description;

  /// Observações pessoais.
  final String? notes;

  /// Endereço completo na internet (ver `ItemLink`).
  final String? link;
  final ImageRef? image;
  final List<String> collectionIds;

  ItemStatus get status => ItemStatus.fromId(statusId);

  /// Sem categoria e em uma coleção só: deixa de existir se sair dela.
  bool get isOnlyInOneCollection =>
      categoryId == null && collectionIds.length == 1;

  /// O que mostrar no lugar da categoria quando o item não tem uma.
  String get withoutCategoryLabel =>
      isOnlyInOneCollection ? 'Só nesta coleção' : 'Só em coleções';

  /// A foto de [image], quando ela está no aparelho.
  Photo? get photo => ImageStorage.instance.photoOf(image);

  /// Começo da descrição, em uma linha só, para as listas.
  String? get descriptionPreview =>
      description?.replaceAll(RegExp(r'\s+'), ' ');

  /// Cópia com os dados do formulário.
  Item edited({
    required String name,
    required String? categoryId,
    required String statusId,
    required String? description,
    required String? notes,
    required String? link,
  }) => Item(
    id: id,
    sync: sync,
    name: name.trim(),
    categoryId: categoryId,
    statusId: statusId,
    description: _clean(description),
    notes: _clean(notes),
    link: link,
    image: image,
    collectionIds: collectionIds,
  );

  Item withImage(ImageRef? image) => Item(
    id: id,
    sync: sync,
    name: name,
    categoryId: categoryId,
    statusId: statusId,
    description: description,
    notes: notes,
    link: link,
    image: image,
    collectionIds: collectionIds,
  );

  Item withStatus(ItemStatus status) => edited(
    name: name,
    categoryId: categoryId,
    statusId: status.id,
    description: description,
    notes: notes,
    link: link,
  );

  Item withCategory(String categoryId) => edited(
    name: name,
    categoryId: categoryId,
    statusId: statusId,
    description: description,
    notes: notes,
    link: link,
  );

  Item withCollections(Iterable<String> collectionIds) => Item(
    id: id,
    sync: sync,
    name: name,
    categoryId: categoryId,
    statusId: statusId,
    description: description,
    notes: notes,
    link: link,
    image: image,
    collectionIds: collectionIds.toList(),
  );

  Item withoutCollection(String collectionId) =>
      withCollections(collectionIds.where((id) => id != collectionId));

  /// Texto em branco vale como não preenchido.
  static String? _clean(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Item withSync(SyncInfo sync) => Item(
    id: id,
    sync: sync,
    name: name,
    categoryId: categoryId,
    statusId: statusId,
    description: description,
    notes: notes,
    link: link,
    image: image,
    collectionIds: collectionIds,
  );

  @override
  Map<String, dynamic> toMap() => {
    'id': id,
    'sync': sync.toMap(),
    'name': name,
    'categoryId': categoryId,
    'statusId': statusId,
    'description': description,
    'notes': notes,
    'link': link,
    'image': image?.toMap(),
    'collectionIds': collectionIds,
  };
}
