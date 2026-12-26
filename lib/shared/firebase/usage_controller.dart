import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

/// A permissão para registrar o uso e as falhas. Começa desligada, e a escolha é de
/// quem está na conta: sair dela apaga a resposta.
class UsageController extends ChangeNotifier {
  UsageController(this._settings);

  final SettingsRepository _settings;

  bool get isAllowed => _settings.isUsageAllowed ?? false;

  /// A pessoa ainda não respondeu.
  bool get needsAnswer => _settings.isUsageAllowed == null;

  Future<void> setAllowed(bool value) async {
    await _settings.saveUsageAllowed(value);
    await refresh();
  }

  /// Aplica a escolha salva, também depois que ela é apagada ao sair da conta.
  Future<void> refresh() async {
    notifyListeners();
    await apply(_settings);
  }

  /// Quem recusa também tem apagado o que ainda não saiu do aparelho.
  static Future<void> apply(SettingsRepository settings) async {
    if (Firebase.apps.isEmpty) return;
    final isOn = (settings.isUsageAllowed ?? false) && !kDebugMode;
    final analytics = FirebaseAnalytics.instance;
    final crashes = FirebaseCrashlytics.instance;
    try {
      await analytics.setConsent(
        analyticsStorageConsentGranted: isOn,
        adStorageConsentGranted: false,
        adUserDataConsentGranted: false,
        adPersonalizationSignalsConsentGranted: false,
      );
      await analytics.setAnalyticsCollectionEnabled(isOn);
      await crashes.setCrashlyticsCollectionEnabled(isOn);
      if (!isOn) {
        await analytics.resetAnalyticsData();
        await crashes.deleteUnsentReports();
      }
    } catch (error) {
      debugPrint('Permissão de uso não aplicada: $error');
    }
  }
}
