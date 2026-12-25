import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

/// De quem são os dados deste aparelho e até onde eles já foram baixados.
class AccountStorage {
  static const String _ownerKey = 'ownerId';
  static const String _cursorKey = 'syncedAt';
  static const String _loadedKey = 'hasLoaded';
  static const String _cleanedKey = 'photosCleanedAt';

  LocalStorage get _storage => LocalStorage.instance;

  /// Entrega os dados do aparelho à conta [userId].
  ///
  /// Os criados antes de existir uma conta passam a ser dela. Se são de outra
  /// conta, saem do aparelho, para uma pessoa não ver o que é da outra.
  Future<void> claim(String userId) async {
    final owner = _storage.settings.get(_ownerKey);
    if (owner == userId) return;

    if (owner != null) await clear();
    await _storage.settings.put(_ownerKey, userId);
  }

  /// Tira do aparelho tudo o que é da conta. Só as preferências do aparelho, como
  /// o tema, continuam.
  Future<void> clear() async {
    await _storage.clearRecords();
    ImageStorage.instance.deleteAll();
    await SettingsRepository().clearAccountSettings();
    final cursors = _storage.settings.keys.where(
      (key) => '$key'.startsWith(_cursorKey),
    );
    await _storage.settings.deleteAll([
      ...cursors,
      _loadedKey,
      _cleanedKey,
      _ownerKey,
    ]);
  }

  /// Os dados da conta já chegaram inteiros a este aparelho alguma vez.
  bool get hasLoaded => _storage.settings.get(_loadedKey) == true;

  Future<void> markLoaded() => _storage.settings.put(_loadedKey, true);

  /// Última limpeza das fotos sem uso na nuvem, por este aparelho.
  DateTime? get photosCleanedAt {
    final saved = _storage.settings.get(_cleanedKey) as String?;
    return saved == null ? null : DateTime.parse(saved);
  }

  Future<void> savePhotosCleaned(DateTime when) =>
      _storage.settings.put(_cleanedKey, when.toIso8601String());

  /// Hora, no servidor, da última mudança baixada de [table].
  DateTime? cursorOf(String table) {
    final saved = _storage.settings.get('$_cursorKey.$table') as String?;
    return saved == null ? null : DateTime.parse(saved);
  }

  Future<void> saveCursor(String table, DateTime cursor) =>
      _storage.settings.put('$_cursorKey.$table', cursor.toIso8601String());
}
