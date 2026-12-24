import 'package:flutter/material.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Preferências deste aparelho. Não vão para a nuvem.
class SettingsRepository {
  static const String _themeModeKey = 'themeMode';
  static const String _localeKey = 'locale';
  static const String _itemOrderKey = 'itemOrder';
  static const String _statusChangesKey = 'statusChangesInDetails';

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

  /// Quantas vezes o status foi mudado pela tela do item, até a dica de mudar
  /// pela lista.
  int get statusChangesInDetails =>
      LocalStorage.instance.settings.get(_statusChangesKey, defaultValue: 0)
          as int;

  Future<void> saveStatusChangesInDetails(int count) =>
      LocalStorage.instance.settings.put(_statusChangesKey, count);

  /// Apaga o que é de quem usa a conta. O tema e o idioma ficam.
  Future<void> clearAccountSettings() {
    final settings = LocalStorage.instance.settings;
    final orders = settings.keys.where(
      (key) => '$key'.startsWith(_itemOrderKey),
    );
    return settings.deleteAll([...orders, _statusChangesKey]);
  }
}
