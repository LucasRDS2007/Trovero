import 'package:flutter/material.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

/// Controla o modo de tema do app (claro/escuro/sistema) e lembra a escolha.
/// Fica num `ChangeNotifierProvider` acima do `MaterialApp`, que lê [mode].
///
/// ```dart
/// // No MaterialApp:
/// themeMode: context.watch<ThemeController>().mode,
///
/// // Para mudar:
/// context.read<ThemeController>().setMode(ThemeMode.dark);
/// ```
class ThemeController extends ChangeNotifier {
  ThemeController(this._settings, [this._usage = const NoUsageLog()])
    : _mode = _settings.themeMode;

  final SettingsRepository _settings;
  final UsageLog _usage;
  ThemeMode _mode;

  /// Modo atual (começa seguindo o sistema).
  ThemeMode get mode => _mode;

  /// Define o modo e salva no aparelho.
  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    _usage.log(UsageEvent.themeChanged, {'theme': mode});
    await _settings.saveThemeMode(mode);
  }

  /// Alterna entre claro e escuro a partir do brilho atualmente exibido.
  Future<void> toggle(Brightness current) =>
      setMode(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}
