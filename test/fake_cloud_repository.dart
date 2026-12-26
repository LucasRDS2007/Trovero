import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:trovero/features/sync/models/cloud_repository.dart';

/// Nuvem de mentira, na memória, com as mesmas regras do banco: cada conta vê só
/// o que é dela e vale a alteração mais recente.
class FakeCloudRepository implements CloudRepository {
  final Map<String, Map<String, dynamic>> _rows = {};
  final Map<String, Uint8List> photos = {};

  /// Conta que está pedindo.
  String userId = 'marina';
  bool isOffline = false;
  int _clock = 0;

  /// Roda no meio de um envio, para simular algo que acontece durante a espera.
  Future<void> Function()? duringPush;

  /// Segura a resposta, para simular uma internet lenta.
  Future<void> Function()? beforePull;
  Future<void> Function()? beforePhoto;

  Map<String, dynamic>? row(String table, String id) =>
      _rows['$table/$userId/$id'];

  @override
  Future<void> push(String table, List<Map<String, dynamic>> rows) async {
    _checkConnection();
    await duringPush?.call();
    for (final row in rows) {
      final key = '$table/${row['user_id']}/${row['id']}';
      final saved = _rows[key];
      if (saved != null && _updatedAt(row).isBefore(_updatedAt(saved))) {
        continue;
      }
      _clock++;
      _rows[key] = {
        // Passa por JSON, como na internet.
        ...jsonDecode(jsonEncode(row)) as Map<String, dynamic>,
        // O banco apaga o conteúdo do que foi excluído (ver `keep_latest`).
        if (row['deleted_at'] != null) ...{
          'name': '',
          for (final column in const [
            'status_names',
            'description',
            'notes',
            'link',
            'image',
            'cover',
            'review',
            'progress',
          ])
            if (row.containsKey(column)) column: null,
          if (row.containsKey('collection_ids')) 'collection_ids': <String>[],
        },
        'synced_at': DateTime.utc(2026).add(Duration(hours: _clock)).toString(),
      };
    }
  }

  @override
  Future<List<Map<String, dynamic>>> pull(
    String table, {
    DateTime? since,
  }) async {
    _checkConnection();
    await beforePull?.call();
    DateTime syncedAt(Map<String, dynamic> row) =>
        DateTime.parse(row['synced_at'] as String);
    return [
      for (final MapEntry(:key, value: row) in _rows.entries)
        if (key.startsWith('$table/$userId/') &&
            (since == null || syncedAt(row).isAfter(since)))
          row,
    ]..sort((a, b) => syncedAt(a).compareTo(syncedAt(b)));
  }

  @override
  Future<void> uploadPhoto(String userId, String fileName, File file) async {
    _checkConnection();
    photos['$userId/$fileName'] = file.readAsBytesSync();
  }

  @override
  Future<Uint8List?> downloadPhoto(String userId, String fileName) async {
    _checkConnection();
    await beforePhoto?.call();
    return photos['$userId/$fileName'];
  }

  /// As que ainda não têm um dia na nuvem.
  final Set<String> recentPhotos = {};

  @override
  Future<List<String>> photosBefore(String userId, DateTime before) async {
    _checkConnection();
    return [
      for (final path in photos.keys)
        if (path.startsWith('$userId/') && !recentPhotos.contains(path))
          path.split('/').last,
    ];
  }

  @override
  Future<void> deletePhotos(String userId, List<String> fileNames) async {
    _checkConnection();
    for (final name in fileNames) {
      photos.remove('$userId/$name');
    }
  }

  @override
  Future<void> deleteAccount(String userId) async {
    _checkConnection();
    _rows.removeWhere((key, _) => key.split('/')[1] == userId);
    photos.removeWhere((path, _) => path.startsWith('$userId/'));
  }

  void _checkConnection() {
    if (isOffline) throw const SocketException('Sem internet');
  }

  static DateTime _updatedAt(Map<String, dynamic> row) =>
      DateTime.parse(row['updated_at'] as String);
}
