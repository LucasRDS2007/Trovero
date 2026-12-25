import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/sync/models/cloud_repository.dart';
import 'package:trovero/features/sync/models/cloud_row.dart';
import 'package:trovero/shared/models/sync_record.dart';
import 'package:trovero/shared/storage/account_storage.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_photo_repository.dart';
import 'package:trovero/shared/storage/local_repository.dart';

/// Deixa o aparelho e a nuvem iguais: envia o que está pendente e baixa o que
/// mudou em outros aparelhos. Se um registro mudou nos dois, vale a alteração
/// mais recente.
class SyncRepository {
  SyncRepository(
    this._auth,
    this._cloud,
    this._categories,
    this._collections,
    this._items,
  );

  final AuthRepository _auth;
  final CloudRepository _cloud;
  final CategoryRepository _categories;
  final CollectionRepository _collections;
  final ItemRepository _items;
  final AccountStorage _account = AccountStorage();

  /// Fotos que não existem na nuvem, para não pedir de novo a cada vez.
  final Set<String> _absentPhotos = {};

  static const int _batchSize = 200;
  static const int _photosAtOnce = 6;

  /// Busca de novo o fim da última vez: uma gravação lenta de outro aparelho
  /// pode ter aparecido depois. Repetir não muda nada.
  static const Duration _overlap = Duration(minutes: 1);

  /// De quanto em quanto tempo a nuvem é limpa.
  static const Duration _cleaningInterval = Duration(days: 7);

  /// Uma foto recente pode ser de um registro que ainda está sendo enviado.
  static const Duration _photoGrace = Duration(days: 1);

  late final Listenable changes = Listenable.merge([
    _categories.changes,
    _collections.changes,
    _items.changes,
  ]);

  /// Alterações que ainda não foram para a nuvem.
  int get pendingCount =>
      _categories.pending.length +
      _collections.pending.length +
      _items.pending.length;

  /// O aparelho está vazio e os dados da conta ainda não chegaram.
  bool get needsFirstLoad => !_account.hasLoaded && isAccountEmpty;

  /// A conta nunca teve nada, nem o que já foi excluído neste aparelho.
  bool get isAccountEmpty =>
      _categories.isEmpty && _collections.isEmpty && _items.isEmpty;

  /// Falha se faltar internet ou se a nuvem recusar. O que já foi feito fica.
  ///
  /// As fotos novas vêm depois, com [downloadPhotos], para a lista não esperar.
  Future<void> sync() async {
    final userId = _auth.account?.id;
    if (userId == null) return;
    await _account.claim(userId);

    // Os itens vão por último, depois das categorias e coleções deles.
    await _push('categories', _categories, userId);
    await _push('collections', _collections, userId);
    await _push('items', _items, userId);

    // Pede tudo de uma vez, porque cada resposta demora, e grava em ordem.
    final [categories, collections, items] = await Future.wait([
      _pull('categories'),
      _pull('collections'),
      _pull('items'),
    ]);
    _checkAccount(userId);
    await _save('categories', categories, _categories);
    await _save('collections', collections, _collections);
    await _save('items', items, _items);
    if (!_account.hasLoaded) await _account.markLoaded();
  }

  /// Baixa as fotos que os registros usam e ainda não estão no aparelho.
  Future<void> downloadPhotos() async {
    final userId = _auth.account?.id;
    if (userId == null) return;

    Future<void> download(String fileName) async {
      if (_absentPhotos.contains(fileName)) return;
      if (ImageStorage.instance.fileOf(fileName).existsSync()) return;
      final bytes = await _cloud.downloadPhoto(userId, fileName);
      _checkAccount(userId);
      if (bytes == null) {
        _absentPhotos.add(fileName);
      } else {
        ImageStorage.instance.saveBytes(fileName, bytes);
      }
    }

    await _eachPhoto(_collections, _collections.getAll(), download);
    await _eachPhoto(_items, _items.getAll(), download);
  }

  /// Apaga da nuvem as fotos que nenhum registro usa mais, uma vez por semana. Chame
  /// depois de [sync]. Na dúvida, a foto fica.
  Future<void> cleanPhotos() async {
    final userId = _auth.account?.id;
    if (userId == null) return;
    final now = DateTime.now();
    final last = _account.photosCleanedAt;
    if (last != null && now.difference(last) < _cleaningInterval) return;

    // As fotos antes dos registros: uma que comece a ser usada agora aparece neles.
    final photos = await _cloud.photosBefore(userId, now.subtract(_photoGrace));
    if (photos.isNotEmpty) {
      // O que a nuvem diz e o que está aqui: basta um dos dois usar.
      final [collections, items] = await Future.wait([
        _cloud.pull('collections'),
        _cloud.pull('items'),
      ]);
      _checkAccount(userId);
      final inUse = {
        ..._photosIn(_collections, collections),
        ..._photosIn(_items, items),
      };
      final unused = photos.where((name) => !inUse.contains(name)).toList();
      if (unused.isNotEmpty) await _cloud.deletePhotos(userId, unused);
      debugPrint('Fotos sem uso apagadas da nuvem: ${unused.length}');
    }
    _checkAccount(userId);
    await _account.savePhotosCleaned(now);
  }

  Set<String> _photosIn<T extends SyncRecord<T>>(
    LocalPhotoRepository<T> local,
    List<Map<String, dynamic>> rows,
  ) => {
    for (final record in [
      ...rows.map((row) => local.read(CloudRow.toRecord(row))),
      ...local.getAll(),
    ])
      ?local.imageOf(record)?.fileName,
  };

  Future<void> _push<T extends SyncRecord<T>>(
    String table,
    LocalRepository<T> local,
    String userId,
  ) async {
    final pending = local.pending;
    for (var start = 0; start < pending.length; start += _batchSize) {
      final batch = pending.sublist(
        start,
        math.min(start + _batchSize, pending.length),
      );
      // A foto antes: assim, um registro na nuvem nunca aponta para uma foto
      // que ainda não chegou.
      await _eachPhoto(local, batch, (fileName) async {
        final file = ImageStorage.instance.fileOf(fileName);
        if (file.existsSync()) {
          await _cloud.uploadPhoto(userId, fileName, file);
        }
      });
      await _cloud.push(table, [
        for (final record in batch) CloudRow.fromRecord(record.toMap(), userId),
      ]);
      _checkAccount(userId);
      await local.markSynced(batch);
    }
  }

  /// O que chegou à nuvem desde a última vez.
  Future<List<Map<String, dynamic>>> _pull(String table) =>
      _cloud.pull(table, since: _account.cursorOf(table)?.subtract(_overlap));

  Future<void> _save<T extends SyncRecord<T>>(
    String table,
    List<Map<String, dynamic>> rows,
    LocalRepository<T> local,
  ) async {
    if (rows.isEmpty) return;
    await local.saveFromCloud(
      local.newerThanSaved(rows.map(CloudRow.toRecord)),
    );
    await _account.saveCursor(
      table,
      DateTime.parse(rows.last['synced_at'] as String),
    );
  }

  /// Roda [action] com a foto de cada um dos [records], algumas por vez.
  Future<void> _eachPhoto<T extends SyncRecord<T>>(
    LocalRepository<T> local,
    List<T> records,
    Future<void> Function(String fileName) action,
  ) async {
    if (local is! LocalPhotoRepository<T>) return;
    final fileNames = {
      for (final record in records) ?local.imageOf(record)?.fileName,
    }.toList();
    for (var start = 0; start < fileNames.length; start += _photosAtOnce) {
      await Future.wait(fileNames.skip(start).take(_photosAtOnce).map(action));
    }
  }

  /// A pessoa pode ter saído da conta durante a espera. Sem isto, os dados dela
  /// seriam gravados na conta seguinte.
  void _checkAccount(String userId) {
    if (_auth.account?.id != userId) {
      throw StateError('A conta mudou durante a sincronização.');
    }
  }
}
