import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Funções que dá para desligar pelo painel do Firebase (Remote Config), sem lançar uma
/// versão nova. Sem internet, vale o último valor recebido ou o padrão daqui.
///
/// Não protegem nada: o que é pago ou limitado precisa ser conferido também no banco.
class FeatureFlags {
  const FeatureFlags();

  static const String _linkPreview = 'link_preview';

  static const Map<String, bool> _defaults = {_linkPreview: true};

  /// Buscar o título e a foto de um link. Depende de outros sites.
  bool get hasLinkPreview => _isOn(_linkPreview);

  bool _isOn(String key) => Firebase.apps.isEmpty
      ? _defaults[key]!
      : FirebaseRemoteConfig.instance.getBool(key);

  /// Usa o que já foi baixado e procura novidades sem segurar a abertura do app.
  static Future<void> start() async {
    final config = FirebaseRemoteConfig.instance;
    await config.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 15),
        minimumFetchInterval: const Duration(hours: 1),
      ),
    );
    await config.setDefaults(_defaults);
    await config.activate();
    unawaited(_update(config));
  }

  static Future<void> _update(FirebaseRemoteConfig config) async {
    try {
      await config.fetchAndActivate();
    } catch (error) {
      debugPrint('Feature flags não atualizadas: $error');
    }
  }
}
