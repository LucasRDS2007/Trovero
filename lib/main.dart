import 'package:trovero/shared/firebase/usage_controller.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/shared/firebase/usage_observer.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';
import 'package:trovero/app_routes.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/widgets/home_tab_motion.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/share/models/link_preview_repository.dart';
import 'package:trovero/features/sync/controllers/sync_notice_controller.dart';
import 'package:trovero/features/sync/models/cloud_repository.dart';
import 'package:trovero/features/sync/models/sync_repository.dart';
import 'package:trovero/features/sync/views/sync_notices.dart';
import 'package:trovero/initializer.dart';
import 'package:trovero/shared/network/network_monitor.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/shared/theme/app_theme.dart';
import 'package:trovero/shared/theme/theme_controller.dart';
import 'package:trovero/shared/widgets/app_scroll_behavior.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Initializer.instance.init();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    this.authRepository = const AuthRepository(),
    this.cloudRepository = const CloudRepository(),
    this.networkMonitor = const NetworkMonitor(),
    this.linkPreviewRepository,
    this.usageLog = const UsageLog(),
  });

  /// Os testes usam versões falsas destes, sem internet.
  final AuthRepository authRepository;
  final CloudRepository cloudRepository;
  final NetworkMonitor networkMonitor;
  final LinkPreviewRepository? linkPreviewRepository;
  final UsageLog usageLog;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: authRepository),
        Provider.value(value: cloudRepository),
        Provider.value(value: networkMonitor),
        Provider.value(value: usageLog),
        Provider(create: (_) => UsageObserver(usageLog)),
        Provider(
          create: (_) => linkPreviewRepository ?? LinkPreviewRepository(),
        ),
        Provider(create: (_) => CategoryRepository()),
        Provider(create: (_) => ItemRepository()),
        Provider(create: (_) => CollectionRepository()),
        Provider(create: (_) => SettingsRepository()),
        Provider(
          create: (context) => SyncRepository(
            context.read(),
            context.read(),
            context.read(),
            context.read(),
            context.read(),
          ),
        ),

        // Controllers globais. Controllers de uma feature específica podem,
        // em vez daqui, ser providos na própria rota.
        ChangeNotifierProvider(
          create: (context) => ThemeController(context.read(), usageLog),
        ),
        ChangeNotifierProvider(
          create: (context) => LocaleController(context.read()),
        ),
        ChangeNotifierProvider(
          create: (context) => UsageController(context.read()),
        ),
        ChangeNotifierProvider(create: (_) => HomeController(usageLog)),
        ChangeNotifierProvider(create: (_) => SyncNoticeController()),
        ChangeNotifierProvider(
          create: (context) =>
              ItemsController(context.read(), context.read(), usage: usageLog),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              CategoriesController(context.read(), context.read(), usageLog),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              CollectionsController(context.read(), context.read(), usageLog),
        ),
      ],
      builder: (context, child) {
        return MaterialApp(
          title: 'Trovero',
          navigatorObservers: [context.read<UsageObserver>()],
          debugShowCheckedModeBanner: false,
          // Os textos do app e os do próprio Flutter, como o calendário.
          locale: context.watch<LocaleController>().locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.watch<ThemeController>().mode,
          scrollBehavior: const AppScrollBehavior(),
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppTheme.systemOverlay(Theme.of(context).brightness),
            child: HomeTabMotion(child: SyncNotices(child: child!)),
          ),
          routes: AppRoutes.routes,
          initialRoute: Initializer.instance.initialRoute,
          onGenerateInitialRoutes: (_) {
            // Sempre a rota do Initializer: na web, o endereço do navegador
            // pularia essa decisão.
            final initialRouteName = Initializer.instance.initialRoute;
            final builder = AppRoutes.routes[initialRouteName]!;
            return [
              MaterialPageRoute(
                settings: RouteSettings(
                  name: initialRouteName,
                  arguments: Initializer.instance.message,
                ),
                builder: builder,
              ),
            ];
          },
        );
      },
    );
  }
}
