import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// De quem são os dados deste aparelho e até onde eles já foram baixados.
class AccountStorage {
  static const String _ownerKey = 'ownerId';
  static const String _cursorKey = 'syncedAt';

  LocalStorage get _storage => LocalStorage.instance;

  /// Entrega os dados do aparelho à conta [userId].
  ///
  /// Os criados antes de existir uma conta passam a ser dela. Se são de outra
  /// conta, saem do aparelho, para uma pessoa não ver o que é da outra.
  Future<void> claim(String userId) async {
    final owner = _storage.settings.get(_ownerKey);
    if (owner == userId) return;

    if (owner != null) {
      await _storage.clearRecords();
      ImageStorage.instance.deleteAll();
      final cursors = _storage.settings.keys.where(
        (key) => '$key'.startsWith(_cursorKey),
      );
      await _storage.settings.deleteAll(cursors.toList());
    }
    await _storage.settings.put(_ownerKey, userId);
  }

  /// Hora, no servidor, da última mudança baixada de [table].
  DateTime? cursorOf(String table) {
    final saved = _storage.settings.get('$_cursorKey.$table') as String?;
    return saved == null ? null : DateTime.parse(saved);
  }

  Future<void> saveCursor(String table, DateTime cursor) =>
      _storage.settings.put('$_cursorKey.$table', cursor.toIso8601String());
}
