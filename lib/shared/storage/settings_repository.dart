import 'package:flutter/material.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Preferências deste aparelho. Não vão para a nuvem.
class SettingsRepository {
  static const String _themeModeKey = 'themeMode';
  static const String _itemOrderKey = 'itemOrder';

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

  /// Nome da ordem dos itens de uma categoria, se a pessoa já mudou.
  String? itemOrderOf(String categoryId) =>
      LocalStorage.instance.settings.get('$_itemOrderKey.$categoryId')
          as String?;

  Future<void> saveItemOrder(String categoryId, String order) =>
      LocalStorage.instance.settings.put('$_itemOrderKey.$categoryId', order);

  Future<void> clearItemOrders() {
    final settings = LocalStorage.instance.settings;
    final orders = settings.keys.where(
      (key) => '$key'.startsWith(_itemOrderKey),
    );
    return settings.deleteAll(orders.toList());
  }
}
