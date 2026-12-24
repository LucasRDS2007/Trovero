import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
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
    with SingleTickerProviderStateMixin {
  /// 0 enquanto as faixas passam; 1 com o sorteado aberto e os botões à mostra.
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  Future<void> _drawAgain() async {
    await _reveal.animateBack(0, duration: const Duration(milliseconds: 200));
    if (mounted) context.read<ItemDrawController>().draw();
  }

  Future<void> _enjoy(Item item, List<String>? statusNames) async {
    final messenger = ScaffoldMessenger.of(context);
    final items = context.read<ItemsController>();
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
              child: ItemDrawReel(
                // Cada sorteio começa a volta de novo.
                key: ObjectKey(draw.reel),
                items: draw.reel,
                winnerIndex: draw.winnerIndex,
                duration: Duration(milliseconds: draw.isFirst ? 2000 : 1300),
                reveal: _reveal,
                onTap: () => _openItem(draw.winner),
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

    return AnimatedBuilder(
      animation: _reveal,
      builder: (context, child) => IgnorePointer(
        ignoring: _reveal.value < 1,
        child: Opacity(opacity: _reveal.value, child: child),
      ),
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          padding: EdgeInsets.fromLTRB(
            AppSizes.xl,
            AppSizes.lg,
            AppSizes.xl,
            MediaQuery.viewPaddingOf(context).bottom + AppSizes.xl,
          ),
          child: Column(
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
      ),
    );
  }
}
