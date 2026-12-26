import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/initializer.dart';
import 'package:trovero/main.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

import 'fake_auth_repository.dart';
import 'fake_cloud_repository.dart';
import 'fake_link_preview_repository.dart';
import 'fake_network_monitor.dart';

/// Os testes procuram os textos em português.
void usePortuguese() {
  final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
  dispatcher.localesTestValue = const [Locale('pt', 'BR')];
  addTearDown(dispatcher.clearLocalesTestValue);
}

/// O app aberto por alguém que já entrou na conta. Cada chamada recria o app
/// inteiro, como fechar e abrir.
Widget signedInApp([
  FakeAuthRepository? auth,
  FakeCloudRepository? cloud,
  FakeNetworkMonitor? network,
  FakeLinkPreviewRepository? previews,
  bool showsTutorial = false,
  UsageLog usage = const UsageLog(),
]) {
  usePortuguese();
  // Só abriria por cima do que cada teste confere.
  if (!showsTutorial) SettingsRepository().saveTutorialSeen();
  final initialRoute = Initializer.instance.initialRoute;
  Initializer.instance.initialRoute = HomePage.route;
  addTearDown(() => Initializer.instance.initialRoute = initialRoute);

  return MainApp(
    key: UniqueKey(),
    authRepository:
        auth ?? FakeAuthRepository(account: FakeAuthRepository.marina),
    cloudRepository: cloud ?? FakeCloudRepository(),
    networkMonitor: network ?? FakeNetworkMonitor(),
    linkPreviewRepository: previews ?? FakeLinkPreviewRepository(),
    usageLog: usage,
  );
}
