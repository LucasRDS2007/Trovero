import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide LocalStorage;
import 'package:firebase_core/firebase_core.dart';
import 'package:trovero/shared/firebase/crash_reports.dart';
import 'package:trovero/shared/firebase/feature_flags.dart';
import 'package:trovero/shared/firebase/usage_controller.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/app_routes.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/shared/network/supabase_config.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Ponto único de inicialização do app, chamado na `main` antes do `runApp`.
///
/// Serve para manter a `main` enxuta: tudo que precisa rodar na largada
/// (Firebase, RemoteConfig, storage, checar sessão...) entra aqui, dentro de
/// [init]. No fim, [init] decide a [initialRoute] e, se for o caso, os
/// argumentos ([message]) que a rota inicial deve receber.
///
/// ```dart
/// Future<void> main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await Initializer.instance.init();
///   runApp(const MainApp());
/// }
/// ```
class Initializer {
  Initializer._();

  /// Instância única (singleton).
  static final Initializer instance = Initializer._();

  /// Rota exibida ao abrir o app. Definida em [init].
  String initialRoute = AppRoutes.initial;

  /// Argumento opcional entregue à rota inicial (via `settings.arguments`).
  Object? message;

  /// Roda as inicializações assíncronas e resolve a rota inicial.
  Future<void> init() async {
    // 0) Locale pt_BR para formatação de datas/moeda (ver Utils).
    Intl.defaultLocale = 'pt_BR';
    await initializeDateFormatting('pt_BR');

    // 1) Serviços/plugins que exigem await antes da UI subir.
    await LocalStorage.instance.load();
    await _startFirebase();
    await ImageStorage.instance.load();
    SupabaseConfig.check();
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );

    // Nas versões de teste, a tela não apaga, para facilitar o uso no celular.
    if (!kReleaseMode) await WakelockPlus.enable();

    // 2) Decide por onde o app começa.
    await _resolveInitialRoute();
  }

  /// O app funciona sem o Firebase: uma falha aqui não pode impedir de abrir.
  Future<void> _startFirebase() async {
    try {
      await Firebase.initializeApp();
      CrashReports.start();
      await UsageController.apply(SettingsRepository());
      await FeatureFlags.start();
    } catch (error) {
      debugPrint('Firebase indisponível: $error');
    }
  }

  /// Quem já entrou vai direto para a Home; os outros, para o Login.
  Future<void> _resolveInitialRoute() async {
    final hasAccount = const AuthRepository().account != null;
    initialRoute = hasAccount ? HomePage.route : AppRoutes.initial;
    message = null;
  }
}
