import 'package:trovero/shared/models/sync_info.dart';
import 'package:trovero/shared/models/sync_record.dart';
import 'package:uuid/uuid.dart';

/// Categoria criada pelo usuário para classificar seus interesses.
class Category extends SyncRecord<Category> {
  const Category({
    required super.id,
    required super.sync,
    required this.name,
    required this.iconKey,
    required this.colorKey,
    this.statusNames,
    this.tracksProgress = false,
  });

  /// Categoria nova, com id próprio.
  factory Category.create({
    required String name,
    required String iconKey,
    required String colorKey,
    List<String>? statusNames,
    bool tracksProgress = false,
  }) => Category(
    id: const Uuid().v4(),
    sync: SyncInfo.now(),
    name: name.trim(),
    iconKey: iconKey,
    colorKey: colorKey,
    statusNames: statusNames,
    tracksProgress: tracksProgress,
  );

  factory Category.fromMap(Map<dynamic, dynamic> map) => Category(
    id: map['id'] as String,
    sync: SyncInfo.fromMap(map['sync'] as Map),
    name: map['name'] as String,
    iconKey: map['iconKey'] as String,
    colorKey: map['colorKey'] as String,
    statusNames: (map['statusNames'] as List?)?.cast<String>(),
    tracksProgress: map['tracksProgress'] as bool? ?? false,
  );

  final String name;

  /// Nome do ícone (ver `CategoryIcon`).
  final String iconKey;

  /// Nome da cor na paleta (ver `CategoryColor`).
  final String colorKey;

  /// Nomes dos três status nesta categoria, na ordem de `ItemStatus.defaults`.
  /// Um nome vazio, ou a lista `null`, vale o padrão.
  final List<String>? statusNames;

  /// Os itens em andamento guardam onde a pessoa parou (`Item.progress`).
  final bool tracksProgress;

  /// Cópia com os dados do formulário.
  Category edited({
    required String name,
    required String iconKey,
    required String colorKey,
    required List<String>? statusNames,
    required bool tracksProgress,
  }) => Category(
    id: id,
    sync: sync,
    name: name.trim(),
    iconKey: iconKey,
    colorKey: colorKey,
    statusNames: statusNames,
    tracksProgress: tracksProgress,
  );

  @override
  Category withSync(SyncInfo sync) => Category(
    id: id,
    sync: sync,
    name: name,
    iconKey: iconKey,
    colorKey: colorKey,
    statusNames: statusNames,
    tracksProgress: tracksProgress,
  );

  @override
  Map<String, dynamic> toMap() => {
    'id': id,
    'sync': sync.toMap(),
    'name': name,
    'iconKey': iconKey,
    'colorKey': colorKey,
    'statusNames': statusNames,
    'tracksProgress': tracksProgress,
  };
}
