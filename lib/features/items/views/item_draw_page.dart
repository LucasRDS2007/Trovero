import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_draw_reel.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_notice.dart';

/// "O que eu curto agora?": sorteia um item que está na lista.
class ItemDrawPage extends StatefulWidget {
  const ItemDrawPage({super.key});

  /// Recebe em `arguments` os itens de onde sortear.
  static const String route = '/items/draw';

  static void open(BuildContext context, List<Item> items) =>
      Navigator.pushNamed(context, route, arguments: items);

  @override
  State<ItemDrawPage> createState() => _ItemDrawPageState();
}

class _ItemDrawPageState extends State<ItemDrawPage>
    with TickerProviderStateMixin {
  static const Duration _revealDuration = Duration(milliseconds: 1300);
  static const Duration _skipDuration = Duration(milliseconds: 200);

  /// A partir daqui os botões funcionam, com os raios ainda se apagando.
  static const Interval _buttonsArrive = Interval(.5, .7);

  /// Sai antes, para os textos dos botões não se misturarem.
  static const Interval _skipLeaves = Interval(.4, .5);

  /// A volta das faixas.
  late final AnimationController _spin = AnimationController(vsync: this)
    ..addStatusListener(_onSpinStatus);

  /// 0 enquanto as faixas passam; 1 com o sorteado aberto e os botões à mostra.
  late final AnimationController _reveal = AnimationController(vsync: this);

  bool _hasStarted = false;
  bool _isSkipping = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    _play();
  }

  @override
  void dispose() {
    _spin.dispose();
    _reveal.dispose();
    super.dispose();
  }

  void _play() {
    _isSkipping = false;
    if (MediaQuery.disableAnimationsOf(context)) {
      _spin.value = 1;
      _reveal.value = 1;
      return;
    }
    final draw = context.read<ItemDrawController>();
    _spin
      ..duration = Duration(
        milliseconds:
            (draw.isFirst ? 2000 : 1300) + (draw.hasNearMiss ? 800 : 0),
      )
      ..forward(from: 0);
  }

  void _onSpinStatus(AnimationStatus status) {
    if (!status.isCompleted || MediaQuery.disableAnimationsOf(context)) return;
    HapticFeedback.heavyImpact();
    _reveal.animateTo(
      1,
      duration: _isSkipping ? _skipDuration : _revealDuration,
    );
  }

  /// Vai direto para o resultado.
  void _skip() {
    if (_spin.isAnimating) {
      _isSkipping = true;
      _spin.animateTo(1, duration: _skipDuration);
    } else if (_reveal.isAnimating) {
      _reveal.animateTo(1, duration: _skipDuration);
    }
  }

  Future<void> _drawAgain() async {
    if (!MediaQuery.disableAnimationsOf(context)) {
      await _reveal.animateBack(0, duration: const Duration(milliseconds: 250));
    }
    if (!mounted) return;
    context.read<ItemDrawController>().draw();
    _play();
  }

  Future<void> _enjoy(Item item, List<String>? statusNames) async {
    final messenger = ScaffoldMessenger.of(context);
    final items = context.read<ItemsController>();
    context.read<UsageLog>().log(UsageEvent.drawAccepted);
    final l10n = context.l10n;
    Navigator.pop(context);
    await items.setStatus(item, ItemStatus.enjoying);
    AppNotice.show(
      messenger,
      icon: LucideIcons.gem,
      message: l10n.drawEnjoying(
        item.name,
        ItemStatus.enjoying.nameIn(l10n, statusNames),
      ),
      actionLabel: l10n.undo,
      onAction: () =>
          items.setStatus(items.byId(item.id) ?? item, ItemStatus.onList),
    );
  }

  void _openItem(Item item) =>
      Navigator.pushReplacementNamed(context, ItemPage.route, arguments: item);

  @override
  Widget build(BuildContext context) {
    final draw = context.watch<ItemDrawController>();

    return Scaffold(
      // Sem campos aqui: o teclado da tela anterior não pode encolher esta.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _title(context),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _skip,
                child: ItemDrawReel(
                  // Cada sorteio começa a volta de novo.
                  key: ObjectKey(draw.reel),
                  items: draw.reel,
                  winnerIndex: draw.winnerIndex,
                  hasNearMiss: draw.hasNearMiss,
                  spin: _spin,
                  reveal: _reveal,
                  onTap: () => _openItem(draw.winner),
                ),
              ),
            ),
            _buttons(context, draw.winner),
          ],
        ),
      ),
    );
  }

  Widget _title(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.sm,
        AppSizes.sm,
        AppSizes.xl,
        AppSizes.sm,
      ),
      child: Row(
        spacing: AppSizes.xs,
        children: [
          AppIconButton(
            icon: LucideIcons.x,
            tooltip: context.l10n.close,
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: AppFittedTitle(
              context.l10n.drawTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall!.copyWith(fontSize: 26),
              minFontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttons(BuildContext context, Item winner) {
    final names = context
        .watch<CategoriesController>()
        .byId(winner.categoryId)
        ?.category
        .statusNames;
    final custom = ItemStatus.enjoying.customNameIn(names);

    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        padding: EdgeInsets.fromLTRB(
          AppSizes.xl,
          AppSizes.lg,
          AppSizes.xl,
          MediaQuery.viewPaddingOf(context).bottom + AppSizes.xl,
        ),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            _during(
              _buttonsArrive.transform,
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSizes.sm,
                children: [
                  AppButton(
                    label: custom == null
                        ? context.l10n.drawEnjoyNow
                        : context.l10n.drawMarkAs(custom),
                    onPressed: () => _enjoy(winner, names),
                  ),
                  AppButton(
                    label: context.l10n.drawAgain,
                    outlined: true,
                    onPressed: _drawAgain,
                  ),
                ],
              ),
            ),
            _during(
              (reveal) => 1 - _skipLeaves.transform(reveal),
              AppButton(
                label: context.l10n.drawSkip,
                outlined: true,
                onPressed: _skip,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Só funciona, e só é lido em voz alta, quando está todo visível.
  Widget _during(double Function(double reveal) opacityAt, Widget child) {
    return AnimatedBuilder(
      animation: _reveal,
      builder: (context, child) {
        final opacity = opacityAt(_reveal.value);
        return IgnorePointer(
          ignoring: opacity < 1,
          child: ExcludeSemantics(
            excluding: opacity < 1,
            child: Opacity(opacity: opacity, child: child),
          ),
        );
      },
      child: child,
    );
  }
}
