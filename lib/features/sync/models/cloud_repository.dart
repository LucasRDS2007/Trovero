import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Tabelas e fotos do usuário no Supabase (ver `supabase/schema.sql`).
class CloudRepository {
  const CloudRepository();

  static const Duration _timeout = Duration(seconds: 30);
  static const Duration _photoTimeout = Duration(minutes: 2);
  static const int _pageSize = 1000;
  static const String _bucket = 'photos';

  SupabaseClient get _client => Supabase.instance.client;

  /// Cria ou atualiza [rows]. Se a nuvem tiver uma versão mais nova de alguma,
  /// ela fica.
  Future<void> push(String table, List<Map<String, dynamic>> rows) => _client
      .from(table)
      .upsert(rows, onConflict: 'user_id,id')
      .timeout(_timeout);

  /// Linhas que chegaram à nuvem depois de [since], ou todas.
  Future<List<Map<String, dynamic>>> pull(
    String table, {
    DateTime? since,
  }) async {
    final rows = <Map<String, dynamic>>[];
    while (true) {
      final query = _client.from(table).select();
      final filtered = since == null
          ? query
          : query.gt('synced_at', since.toIso8601String());
      final page = await filtered
          .order('synced_at', ascending: true)
          .order('id', ascending: true)
          .range(rows.length, rows.length + _pageSize - 1)
          .timeout(_timeout);
      rows.addAll(page);
      if (page.length < _pageSize) return rows;
    }
  }

  /// Envia a foto, se ela ainda não estiver lá.
  Future<void> uploadPhoto(String userId, String fileName, File file) async {
    final path = '$userId/$fileName';
    final photos = _client.storage.from(_bucket);
    if (await photos.exists(path).timeout(_timeout)) return;
    await photos
        .upload(
          path,
          file,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
          ),
        )
        .timeout(_photoTimeout);
  }

  /// A foto, ou `null` se ela não existe na nuvem.
  Future<Uint8List?> downloadPhoto(String userId, String fileName) async {
    final path = '$userId/$fileName';
    try {
      return await _client.storage
          .from(_bucket)
          .download(path)
          .timeout(_photoTimeout);
    } on StorageException catch (error) {
      if (error.statusCode == '404' || error.error == 'not_found') return null;
      rethrow;
    }
  }

  /// Fotos da conta que chegaram à nuvem antes de [before].
  Future<List<String>> photosBefore(String userId, DateTime before) async {
    final names = <String>[];
    for (var offset = 0; ; offset += _pageSize) {
      final files = await _client.storage
          .from(_bucket)
          .list(
            path: userId,
            searchOptions: SearchOptions(limit: _pageSize, offset: offset),
          )
          .timeout(_timeout);
      for (final file in files) {
        final createdAt = DateTime.tryParse(file.createdAt ?? '');
        if (createdAt != null && createdAt.isBefore(before)) {
          names.add(file.name);
        }
      }
      if (files.length < _pageSize) return names;
    }
  }

  Future<void> deletePhotos(String userId, List<String> fileNames) async {
    for (var start = 0; start < fileNames.length; start += _pageSize) {
      await _client.storage
          .from(_bucket)
          .remove([
            for (final name in fileNames.skip(start).take(_pageSize))
              '$userId/$name',
          ])
          .timeout(_timeout);
    }
  }

  /// Apaga para sempre a conta em uso, com tudo o que é dela na nuvem.
  Future<void> deleteAccount(String userId) async {
    // Primeiro as fotos: sem a conta, não daria mais para chegar até elas.
    final photos = _client.storage.from(_bucket);
    while (true) {
      final files = await photos
          .list(
            path: userId,
            searchOptions: const SearchOptions(limit: _pageSize),
          )
          .timeout(_timeout);
      if (files.isEmpty) break;
      final removed = await photos
          .remove([for (final file in files) '$userId/${file.name}'])
          .timeout(_timeout);
      if (removed.isEmpty) throw StateError('As fotos não foram apagadas.');
    }
    await _client.rpc<void>('delete_account').timeout(_timeout);
  }
}
