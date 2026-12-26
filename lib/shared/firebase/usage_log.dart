import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:trovero/shared/firebase/usage_event.dart';

/// Registra o uso das funções no Firebase Analytics, só com a permissão da pessoa
/// (`UsageController`). Nunca leva o que ela escreveu: um detalhe só pode ser uma
/// opção do app, sim ou não, ou uma quantidade.
class UsageLog {
  const UsageLog();

  /// Falso nos testes e se o Firebase não abriu.
  bool get isAvailable => Firebase.apps.isNotEmpty;

  void log(UsageEvent event, [Map<String, Object> details = const {}]) {
    // O Firebase usa este nome para lojas e perde o evento inteiro.
    assert(!details.containsKey('items'), 'Use item_count.');
    final parameters = {
      for (final MapEntry(:key, :value) in details.entries)
        key: ?_valueOf(value),
    };
    if (isAvailable) send(event.key, parameters);
  }

  /// Um texto para o app nos testes e, no app publicado, é descartado.
  static Object? _valueOf(Object value) {
    assert(
      value is Enum || value is UsageOption || value is bool || value is int,
      'Texto não pode ser registrado.',
    );
    return switch (value) {
      Enum() => value.name,
      UsageOption() => value.id,
      bool() => value ? 'yes' : 'no',
      int() => value,
      _ => null,
    };
  }

  /// [name] é o nome de uma rota ou de uma área, sempre fixo no código.
  void screen(String name) {
    if (isAvailable) send('screen_view', {'screen_name': name});
  }

  @protected
  void send(String name, Map<String, Object> parameters) => unawaited(
    FirebaseAnalytics.instance
        .logEvent(
          name: name,
          parameters: parameters.isEmpty ? null : parameters,
        )
        .catchError((Object error) => debugPrint('Uso não registrado: $error')),
  );

  /// Começo da faixa em que [count] está: basta saber se há poucos ou muitos.
  static int rangeOf(int count) => const [
    250,
    100,
    50,
    25,
    10,
    5,
    1,
    0,
  ].firstWhere((start) => count >= start);
}

/// Não registra nada. É o padrão dos controllers, e o que o treino usa.
class NoUsageLog extends UsageLog {
  const NoUsageLog();

  @override
  bool get isAvailable => false;
}
