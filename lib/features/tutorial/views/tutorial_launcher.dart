import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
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
  bool _hasChecked = false;

  /// Só depois que os dados da conta chegam dá para saber se ela está vazia.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isLoading = context.watch<SyncController>().isFirstLoad;
    if (isLoading || _hasChecked) return;
    _hasChecked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  /// Algo compartilhado por outro app pode ter aberto um item antes.
  bool get _isInFront =>
      mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  Future<void> _open() async {
    if (!_isInFront) return;
    await UsageConsentSheet.showIfNeeded(context);
    if (!mounted) return;
    _logLibrarySize();
    if (context.read<SyncController>().isNewcomer && _isInFront) {
      Navigator.pushNamed(context, TutorialPage.route);
    }
  }

  void _logLibrarySize() =>
      context.read<UsageLog>().log(UsageEvent.librarySize, {
        'categories': UsageLog.rangeOf(
          context.read<CategoriesController>().summaries.length,
        ),
        'items': UsageLog.rangeOf(context.read<ItemsController>().items.length),
        'collections': UsageLog.rangeOf(
          context.read<CollectionsController>().summaries.length,
        ),
      });

  @override
  Widget build(BuildContext context) => widget.child;
}
