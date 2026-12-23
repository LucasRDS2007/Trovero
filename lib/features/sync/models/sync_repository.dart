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

  static const int _batchSize = 200;
  static const int _photosAtOnce = 6;

  /// Busca de novo o fim da última vez: uma gravação lenta de outro aparelho
  /// pode ter aparecido depois. Repetir não muda nada.
  static const Duration _overlap = Duration(minutes: 1);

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

  /// Falha se faltar internet ou se a nuvem recusar. O que já foi feito fica.
  Future<void> sync() async {
    final userId = _auth.account?.id;
    if (userId == null) return;
    await _account.claim(userId);

    // Os itens vão por último, depois das categorias e coleções deles.
    await _push('categories', _categories, userId);
    await _push('collections', _collections, userId);
    await _push('items', _items, userId);

    await _pull('categories', _categories, userId);
    await _pull('collections', _collections, userId);
    await _pull('items', _items, userId);
  }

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

  Future<void> _pull<T extends SyncRecord<T>>(
    String table,
    LocalRepository<T> local,
    String userId,
  ) async {
    final cursor = _account.cursorOf(table);
    final rows = await _cloud.pull(table, since: cursor?.subtract(_overlap));
    _checkAccount(userId);
    if (rows.isEmpty) return;

    final newer = local.newerThanSaved(rows.map(CloudRow.toRecord));
    await _eachPhoto(local, newer, (fileName) async {
      final file = ImageStorage.instance.fileOf(fileName);
      if (file.existsSync()) return;
      final bytes = await _cloud.downloadPhoto(userId, fileName);
      _checkAccount(userId);
      if (bytes != null) ImageStorage.instance.saveBytes(fileName, bytes);
    });
    await local.saveFromCloud(newer);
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
