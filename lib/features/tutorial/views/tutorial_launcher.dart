import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/tutorial/views/tutorial_page.dart';

/// Em volta da Home: abre o tutorial uma vez, para quem entra com a conta vazia.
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

  void _open() {
    if (!mounted || !context.read<SyncController>().isNewcomer) return;
    // Algo compartilhado por outro app pode ter aberto um item antes.
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.pushNamed(context, TutorialPage.route);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
