import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/auth/controllers/confirm_email_controller.dart';
import 'package:trovero/features/auth/controllers/login_controller.dart';
import 'package:trovero/features/auth/controllers/recover_password_controller.dart';
import 'package:trovero/features/auth/controllers/sign_up_controller.dart';
import 'package:trovero/features/auth/views/confirm_email_page.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/auth/views/recover_password_page.dart';
import 'package:trovero/features/auth/views/sign_up_page.dart';
import 'package:trovero/features/auth/views/widgets/account_language.dart';
import 'package:trovero/features/categories/controllers/category_form_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/categories/views/category_page.dart';
import 'package:trovero/features/collections/controllers/add_items_controller.dart';
import 'package:trovero/features/collections/controllers/collection_form_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/collections/views/add_items_page.dart';
import 'package:trovero/features/collections/views/collection_form_page.dart';
import 'package:trovero/features/collections/views/collection_page.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/controllers/item_form_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/item_draw_page.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/journal/controllers/journal_controller.dart';
import 'package:trovero/features/journal/views/journal_page.dart';
import 'package:trovero/features/photos/controllers/photo_crop_controller.dart';
import 'package:trovero/features/photos/views/photo_crop_page.dart';
import 'package:trovero/features/search/controllers/item_search_controller.dart';
import 'package:trovero/features/search/views/search_page.dart';
import 'package:trovero/features/share/controllers/share_card_controller.dart';
import 'package:trovero/features/share/views/share_card_page.dart';
import 'package:trovero/features/share/views/share_receiver.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/tutorial/models/app_tip.dart';
import 'package:trovero/features/tutorial/views/how_to_use_page.dart';
import 'package:trovero/features/tutorial/views/tip_page.dart';
import 'package:trovero/features/tutorial/views/tutorial_launcher.dart';
import 'package:trovero/features/tutorial/views/tutorial_page.dart';
import 'package:trovero/l10n/l10n.dart';

/// Mapa central de rotas nomeadas do app.
///
/// Cada tela expõe sua própria `static const route` (ex.: [LoginPage.route]) e é
/// registrada aqui. Para navegar:
///
/// ```dart
/// Navigator.pushNamed(context, LoginPage.route);
/// // com argumento:
/// Navigator.pushNamed(context, OutraPage.route, arguments: algumObjeto);
/// ```
class AppRoutes {
  const AppRoutes._();

  /// Rota exibida ao abrir o app sem uma conta.
  static const String initial = LoginPage.route;

  /// Rotas disponíveis. Registre cada tela nova aqui.
  static final Map<String, WidgetBuilder> routes = {
    LoginPage.route: (_) => ChangeNotifierProvider(
      create: (context) => LoginController(context.read()),
      child: const LoginPage(),
    ),
    SignUpPage.route: (context) => ChangeNotifierProvider(
      create: (_) =>
          SignUpController(context.read(), language: context.l10n.localeName),
      child: const SignUpPage(),
    ),
    ConfirmEmailPage.route: (context) {
      final account =
          ModalRoute.of(context)!.settings.arguments as EmailToConfirm;
      return ChangeNotifierProvider(
        create: (_) => ConfirmEmailController(
          context.read(),
          email: account.email,
          newPassword: account.newPassword,
        ),
        child: const ConfirmEmailPage(),
      );
    },
    RecoverPasswordPage.route: (context) => ChangeNotifierProvider(
      create: (_) => RecoverPasswordController(
        context.read(),
        email: ModalRoute.of(context)!.settings.arguments as String? ?? '',
      ),
      child: const RecoverPasswordPage(),
    ),
    // A Home fica aberta enquanto alguém está na conta, e a sincronização, com
    // ela.
    HomePage.route: (_) => ChangeNotifierProvider(
      lazy: false,
      create: (context) => SyncController(
        context.read(),
        context.read(),
        context.read(),
        context.read(),
      ),
      child: const AccountLanguage(
        child: ShareReceiver(child: TutorialLauncher(child: HomePage())),
      ),
    ),
    TutorialPage.route: (context) {
      // Ao abrir, e não no fim: quem pula também não quer ver de novo.
      context.read<SettingsRepository>().saveTutorialSeen();
      return const TutorialPage();
    },
    HowToUsePage.route: (_) => const HowToUsePage(),
    TipPage.route: (context) =>
        TipPage(tip: ModalRoute.of(context)!.settings.arguments as AppTip),
    ItemDrawPage.route: (context) {
      final items = ModalRoute.of(context)!.settings.arguments as List<Item>;
      return ChangeNotifierProvider(
        create: (_) => ItemDrawController(items, usage: context.read()),
        child: const ItemDrawPage(),
      );
    },
    CategoryPage.route: (context) {
      final summary =
          ModalRoute.of(context)!.settings.arguments as CategorySummary;
      return CategoryPage(summary: summary);
    },
    // Sem argumento, cria; com uma categoria, edita.
    CategoryFormPage.route: (context) {
      final category = ModalRoute.of(context)!.settings.arguments as Category?;
      return ChangeNotifierProvider(
        create: (context) => CategoryFormController(context.read(), category),
        child: const CategoryFormPage(),
      );
    },
    CollectionPage.route: (context) {
      final summary =
          ModalRoute.of(context)!.settings.arguments as CollectionSummary;
      return CollectionPage(summary: summary);
    },
    // Sem argumento, cria; com uma coleção, edita.
    CollectionFormPage.route: (context) {
      final summary =
          ModalRoute.of(context)!.settings.arguments as CollectionSummary?;
      return ChangeNotifierProvider(
        create: (context) => CollectionFormController(context.read(), summary),
        child: const CollectionFormPage(),
      );
    },
    AddItemsPage.route: (context) {
      final collection =
          ModalRoute.of(context)!.settings.arguments as ItemCollection;
      return ChangeNotifierProvider(
        create: (context) =>
            AddItemsController(context.read(), context.read(), collection),
        child: const AddItemsPage(),
      );
    },
    ItemPage.route: (context) {
      final item = ModalRoute.of(context)!.settings.arguments as Item;
      return ItemPage(item: item);
    },
    ShareCardPage.route: (context) => ChangeNotifierProvider(
      create: (_) => ShareCardController(context.read()),
      child: ShareCardPage(
        card: ModalRoute.of(context)!.settings.arguments as ShareCard,
      ),
    ),
    JournalPage.route: (_) => ChangeNotifierProvider(
      create: (context) => JournalController(context.read()),
      child: const JournalPage(),
    ),
    SearchPage.route: (_) => ChangeNotifierProvider(
      create: (context) => ItemSearchController(context.read()),
      child: const SearchPage(),
    ),
    // Abra com `PhotoPicker.show`.
    PhotoCropPage.route: (context) {
      final arguments =
          ModalRoute.of(context)!.settings.arguments as PhotoCropArguments;
      return ChangeNotifierProvider(
        create: (_) =>
            PhotoCropController(arguments.photo, arguments.imageRatio),
        child: PhotoCropPage(name: arguments.name, color: arguments.color),
      );
    },
    // Abra com `ItemFormPage.create` ou `ItemFormPage.edit`.
    ItemFormPage.route: (context) {
      final arguments =
          ModalRoute.of(context)!.settings.arguments as ItemFormArguments;
      return ChangeNotifierProvider(
        create: (context) => ItemFormController(
          context.read(),
          context.read(),
          arguments,
          context.read<UsageLog>(),
        ),
        child: const ItemFormPage(),
      );
    },
  };
}
