import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/profile/views/widgets/usage_consent_sheet.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/tutorial/views/tutorial_page.dart';

/// Em volta da Home: pede, uma vez, a permissão de registrar o uso e abre o tutorial para
/// quem entra com a conta vazia. A permissão vem antes, para o tutorial poder contar.
class TutorialLauncher extends StatefulWidget {
  const TutorialLauncher({super.key, required this.child});

  final Widget child;

  @override
  State<TutorialLauncher> createState() => _TutorialLauncherState();
}

class _TutorialLauncherState extends State<TutorialLauncher> {
  bool _hasStarted = false;

  /// Decidido assim que os dados da conta chegam: criar algo antes de o tutorial abrir
  /// não pode fazer a pessoa perdê-lo.
  bool? _isNewcomer;

  /// Se outra tela estiver aberta, espera a volta para a Home, que chama isto de novo.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sync = context.watch<SyncController>();
    final isInFront = ModalRoute.isCurrentOf(context) ?? false;
    if (sync.isFirstLoad) return;
    _isNewcomer ??= sync.isNewcomer;
    if (!isInFront || _hasStarted) return;
    _hasStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  /// Algo compartilhado por outro app pode abrir um item no meio.
  bool get _isInFront =>
      mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  Future<void> _start() async {
    if (_isInFront) await UsageConsentSheet.showIfNeeded(context);
    if (!mounted) return;
    if (!_isInFront) {
      _hasStarted = false;
      return;
    }
    _logLibrarySize();
    if (!_isNewcomer!) return;
    final settings = context.read<SettingsRepository>();
    await Navigator.pushNamed(context, TutorialPage.route);
    // Só ao sair dele: se o app for fechado no meio, o tutorial volta. Quem pula também
    // não quer ver de novo.
    await settings.saveTutorialSeen();
  }

  void _logLibrarySize() =>
      context.read<UsageLog>().log(UsageEvent.librarySize, {
        'categories': UsageLog.rangeOf(
          context.read<CategoriesController>().summaries.length,
        ),
        'item_count': UsageLog.rangeOf(
          context.read<ItemsController>().items.length,
        ),
        'collections': UsageLog.rangeOf(
          context.read<CollectionsController>().summaries.length,
        ),
      });

  @override
  Widget build(BuildContext context) => widget.child;
}
