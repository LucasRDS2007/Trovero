import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:trovero/shared/models/sync_record.dart';

/// Base dos repositórios: lê e grava registros em uma caixa do Hive, cuidando
/// dos dados de sincronização.
abstract class LocalRepository<T extends SyncRecord<T>> {
  LocalRepository(this._box, this._fromMap);

  final Box<Map<dynamic, dynamic>> _box;
  final T Function(Map<dynamic, dynamic> map) _fromMap;

  /// Avisa sempre que algo é gravado.
  Listenable get changes => _box.listenable();

  /// Registros não excluídos, dos mais recentes para os mais antigos.
  List<T> getAll() {
    return _box.values
        .map(_fromMap)
        .where((record) => !record.sync.isDeleted)
        .toList()
      ..sort((a, b) => b.sync.createdAt.compareTo(a.sync.createdAt));
  }

  /// O registro salvo com este [id], se existir e não estiver excluído.
  T? byId(String id) {
    final map = _box.get(id);
    final record = map == null ? null : _fromMap(map);
    return record == null || record.sync.isDeleted ? null : record;
  }

  /// Cria ou atualiza.
  Future<void> save(T record) =>
      _box.put(record.id, record.withSync(record.sync.touched()).toMap());

  /// Marca como excluídos, sem apagar, para a sincronização avisar a nuvem.
  Future<void> deleteAll(Iterable<T> records) => _box.putAll({
    for (final record in records)
      record.id: record.withSync(record.sync.deleted()).toMap(),
  });
}
