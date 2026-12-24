import 'package:flutter/widgets.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

/// O idioma do app, escolhido no Perfil e lembrado no aparelho.
class LocaleController extends ChangeNotifier {
  LocaleController(this._settings) : _locale = _settings.locale;

  final SettingsRepository _settings;
  Locale? _locale;

  /// `null` segue o celular.
  Locale? get locale => _locale;

  Future<void> setLocale(Locale? locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    await _settings.saveLocale(locale);
  }
}
