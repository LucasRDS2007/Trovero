import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Avisa o Firebase das falhas. Vão só o tipo do erro e onde ele aconteceu: a mensagem
/// poderia conter algo que a pessoa escreveu.
abstract final class CrashReports {
  static void start() {
    final showError = FlutterError.onError;
    FlutterError.onError = (details) {
      showError?.call(details);
      if (!details.silent) {
        _report(details.exception, details.stack, isFatal: true);
      }
    };
    // Fora das telas, quase sempre é a rede: não derruba o app.
    PlatformDispatcher.instance.onError = (error, stack) {
      _report(error, stack, isFatal: false);
      return false;
    };
  }

  static void _report(
    Object error,
    StackTrace? stack, {
    required bool isFatal,
  }) => unawaited(
    FirebaseCrashlytics.instance
        .recordError(
          '${error.runtimeType}',
          stack,
          fatal: isFatal,
          printDetails: false,
        )
        .catchError((_) {}),
  );
}
