import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/app_routes.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/features/home/views/widgets/home_tab_motion.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_exit.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_guide.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_intro.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_sandbox.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_spotlight.dart';

/// Tutorial: uma explicação para ler e, depois, as telas de verdade do app, com dados
/// de treino e um guia no topo que diz o próximo passo.
class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  static const String route = '/tutorial';

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  bool _isTraining = false;

  @override
  Widget build(BuildContext context) => Material(
    child: AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      child: _isTraining
          ? const TutorialSandbox(child: _TrainingApp())
          : TutorialIntro(onStart: () => setState(() => _isTraining = true)),
    ),
  );
}

class _TrainingApp extends StatefulWidget {
  const _TrainingApp();

  @override
  State<_TrainingApp> createState() => _TrainingAppState();
}

class _TrainingAppState extends State<_TrainingApp> {
  final GlobalKey<NavigatorState> _navigator = GlobalKey();
  final HeroController _heroes = MaterialApp.createMaterialHeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  /// O voltar do celular vale para o treino; na primeira tela dele, sai.
  Future<void> _onBack() async {
    final wasHandled = await _navigator.currentState!.maybePop();
    if (!wasHandled && mounted) await TutorialExit.leave(context);
  }

  Route<void> _routeFor(RouteSettings settings) => MaterialPageRoute(
    settings: settings,
    // A Home do app também sincroniza e recebe o que outros apps compartilham.
    builder: settings.name == HomePage.route
        ? (_) => const HomePage()
        : AppRoutes.routes[settings.name]!,
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Column(
        children: [
          const TutorialGuide(),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              // À parte: senão, a tela aberta esconderia o guia do leitor de tela.
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: TutorialSpotlight(child: _app(context)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _app(BuildContext context) => HomeTabMotion(
    // Os avisos ficam no treino, e as faixas não voam para a tela de trás.
    child: ScaffoldMessenger(
      child: HeroMode(
        enabled: false,
        child: Navigator(
          key: _navigator,
          observers: [context.read<TutorialController>().observer, _heroes],
          onGenerateRoute: _routeFor,
          onGenerateInitialRoutes: (_, _) => [
            _routeFor(const RouteSettings(name: HomePage.route)),
          ],
        ),
      ),
    ),
  );
}
