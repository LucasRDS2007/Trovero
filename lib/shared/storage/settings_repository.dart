import 'package:flutter/material.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Preferências deste aparelho. Não vão para a nuvem.
class SettingsRepository {
  static const String _themeModeKey = 'themeMode';
  static const String _localeKey = 'locale';
  static const String _itemOrderKey = 'itemOrder';
  static const String _hintKey = 'changesUntilHint';

  /// Sem nada salvo, segue o sistema.
  ThemeMode get themeMode {
    final saved = LocalStorage.instance.settings.get(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      LocalStorage.instance.settings.put(_themeModeKey, mode.name);

  /// O idioma escolhido, ou `null` para seguir o celular.
  Locale? get locale {
    final saved = LocalStorage.instance.settings.get(_localeKey) as String?;
    return saved == null ? null : Locale(saved);
  }

  Future<void> saveLocale(Locale? locale) =>
      LocalStorage.instance.settings.put(_localeKey, locale?.languageCode);

  /// Nome da ordem dos itens de uma categoria, se a pessoa já mudou.
  String? itemOrderOf(String categoryId) =>
      LocalStorage.instance.settings.get('$_itemOrderKey.$categoryId')
          as String?;

  Future<void> saveItemOrder(String categoryId, String order) =>
      LocalStorage.instance.settings.put('$_itemOrderKey.$categoryId', order);

  /// Quantas mudanças pela tela do item faltam para a dica de um atalho, se a conta
  /// já começou.
  int? changesUntilHint(String hint) =>
      LocalStorage.instance.settings.get('$_hintKey.$hint') as int?;

  Future<void> saveChangesUntilHint(String hint, int count) =>
      LocalStorage.instance.settings.put('$_hintKey.$hint', count);

  /// Apaga o que é de quem usa a conta. O tema e o idioma ficam.
  Future<void> clearAccountSettings() {
    final settings = LocalStorage.instance.settings;
    return settings.deleteAll([
      for (final key in settings.keys)
        if ('$key'.startsWith(_itemOrderKey) || '$key'.startsWith(_hintKey))
          key,
    ]);
  }
}
