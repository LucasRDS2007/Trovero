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

  /// Nada gravado, nem registros excluídos.
  bool get isEmpty => _box.isEmpty;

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
    final record = _saved(id);
    return record == null || record.sync.isDeleted ? null : record;
  }

  /// Registros que ainda não foram para a nuvem, inclusive os excluídos.
  List<T> get pending => _box.values
      .map(_fromMap)
      .where((record) => record.sync.isPending)
      .toList();

  /// Marca como enviados. Os que mudaram durante o envio continuam pendentes.
  Future<void> markSynced(Iterable<T> records) => _box.putAll({
    for (final record in records)
      if (_isSameVersion(_saved(record.id), record))
        record.id: record.withSync(record.sync.synced()).toMap(),
  });

  /// Dos registros que vieram da nuvem, os que precisam ser gravados aqui.
  List<T> newerThanSaved(Iterable<Map<String, dynamic>> maps) =>
      maps.map(_fromMap).where(_isNewer).toList();

  /// Grava o que veio da nuvem, sem marcar como pendente.
  Future<void> saveFromCloud(Iterable<T> records) => _box.putAll({
    // Confere de novo: a pessoa pode ter mudado algo durante a espera.
    for (final record in records)
      if (_isNewer(record)) record.id: record.toMap(),
  });

  /// Lê um registro sem gravar.
  T read(Map<dynamic, dynamic> map) => _fromMap(map);

  T? _saved(String id) {
    final map = _box.get(id);
    return map == null ? null : _fromMap(map);
  }

  bool _isNewer(T fromCloud) {
    final saved = _saved(fromCloud.id);
    if (saved == null) return !fromCloud.sync.isDeleted;
    if (saved.sync.isPending) {
      return !saved.sync.updatedAt.isAfter(fromCloud.sync.updatedAt);
    }
    return !_isSameVersion(saved, fromCloud);
  }

  bool _isSameVersion(T? saved, T record) =>
      saved != null &&
      saved.sync.updatedAt.isAtSameMomentAs(record.sync.updatedAt);

  /// Cria ou atualiza.
  Future<void> save(T record) =>
      _box.put(record.id, record.withSync(record.sync.touched()).toMap());

  /// Desfaz a exclusão de [record]. Devolve `false` se ele não está mais no aparelho,
  /// como depois de sair da conta.
  Future<bool> restore(T record) async {
    final saved = _saved(record.id);
    if (saved == null || !saved.sync.isDeleted) return false;
    // Parte da versão excluída: a volta precisa ser a mais recente das duas.
    await save(record.withSync(saved.sync.restored()));
    return true;
  }

  /// Marca como excluídos, sem apagar, para a sincronização avisar a nuvem.
  Future<void> deleteAll(Iterable<T> records) => _box.putAll({
    for (final record in records)
      // Parte da versão salva: a exclusão precisa ser mais recente que ela.
      record.id: record
          .withSync((_saved(record.id) ?? record).sync.deleted())
          .toMap(),
  });
}
