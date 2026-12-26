import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/features/tutorial/models/training_records.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

/// Troca, para tudo o que está dentro, os dados da conta por outros vazios, que só
/// existem na memória e somem ao sair, a não ser que a pessoa guarde
/// ([TrainingRecords]).
class TutorialSandbox extends StatefulWidget {
  const TutorialSandbox({super.key, required this.child});

  final Widget child;

  @override
  State<TutorialSandbox> createState() => _TutorialSandboxState();
}

class _TutorialSandboxState extends State<TutorialSandbox> {
  final LocalStorage _storage = LocalStorage.training();
  late final TrainingRecords _records = TrainingRecords(_storage);
  late final Future<void> _loading = _storage.load(inMemory: true);

  @override
  void dispose() {
    unawaited(_discard());
    super.dispose();
  }

  Future<void> _discard() async {
    await _loading;
    await _records.discard();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loading,
      builder: (context, loading) =>
          loading.connectionState == ConnectionState.done
          ? _providers(context.l10n)
          : const SizedBox.shrink(),
    );
  }

  Widget _providers(AppLocalizations l10n) => MultiProvider(
    providers: [
      Provider.value(value: _records),
      Provider(create: (_) => CategoryRepository(_storage)),
      Provider(create: (_) => ItemRepository(_storage)),
      Provider(create: (_) => CollectionRepository(_storage)),
      Provider(create: (_) => SettingsRepository(_storage)),
      ChangeNotifierProvider<HomeController>(
        create: (_) => _TrainingHomeController(),
      ),
      ChangeNotifierProvider(
        create: (context) => ItemsController(
          context.read(),
          context.read(),
          // A avaliação não faz parte do básico, e interromperia o treino.
          asksReview: false,
        ),
      ),
      ChangeNotifierProvider(
        create: (context) =>
            CategoriesController(context.read(), context.read()),
      ),
      ChangeNotifierProvider(
        create: (context) =>
            CollectionsController(context.read(), context.read()),
      ),
      ChangeNotifierProvider(
        create: (context) => TutorialController(
          context.read(),
          context.read(),
          context.read(),
          context.read(),
          _records,
          l10n,
          context.read<UsageLog>(),
        ),
      ),
    ],
    child: widget.child,
  );
}

/// Sem o Perfil: sair ou excluir ali valeria para a conta de verdade.
class _TrainingHomeController extends HomeController {
  @override
  void select(HomeTab tab) {
    if (tab != HomeTab.profile) super.select(tab);
  }
}
