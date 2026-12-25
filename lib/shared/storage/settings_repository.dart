import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Preferências deste aparelho. Não vão para a nuvem.
class SettingsRepository {
  SettingsRepository([LocalStorage? storage])
    : _storage = storage ?? LocalStorage.instance;

  final LocalStorage _storage;

  Box<dynamic> get _settings => _storage.settings;

  static const String _themeModeKey = 'themeMode';
  static const String _localeKey = 'locale';
  static const String _itemOrderKey = 'itemOrder';
  static const String _hintKey = 'changesUntilHint';
  static const String _tutorialKey = 'hasSeenTutorial';

  /// Sem nada salvo, segue o sistema.
  ThemeMode get themeMode {
    final saved = _settings.get(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _settings.put(_themeModeKey, mode.name);

  /// O idioma escolhido, ou `null` para seguir o celular.
  Locale? get locale {
    final saved = _settings.get(_localeKey) as String?;
    return saved == null ? null : Locale(saved);
  }

  Future<void> saveLocale(Locale? locale) =>
      _settings.put(_localeKey, locale?.languageCode);

  /// Nome da ordem dos itens de uma categoria, se a pessoa já mudou.
  String? itemOrderOf(String categoryId) =>
      _settings.get('$_itemOrderKey.$categoryId') as String?;

  Future<void> saveItemOrder(String categoryId, String order) =>
      _settings.put('$_itemOrderKey.$categoryId', order);

  /// Quantas mudanças pela tela do item faltam para a dica de um atalho, se a conta
  /// já começou.
  int? changesUntilHint(String hint) =>
      _settings.get('$_hintKey.$hint') as int?;

  Future<void> saveChangesUntilHint(String hint, int count) =>
      _settings.put('$_hintKey.$hint', count);

  /// O tutorial abre sozinho uma vez só.
  bool get hasSeenTutorial => _settings.get(_tutorialKey) == true;

  Future<void> saveTutorialSeen() => _settings.put(_tutorialKey, true);

  /// Apaga o que é de quem usa a conta. O tema e o idioma ficam.
  Future<void> clearAccountSettings() {
    return _settings.deleteAll([
      _tutorialKey,
      for (final key in _settings.keys)
        if ('$key'.startsWith(_itemOrderKey) || '$key'.startsWith(_hintKey))
          key,
    ]);
  }
}
