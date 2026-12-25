import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/models/item_review.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_card.dart';
import 'package:trovero/features/share/controllers/share_card_controller.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/share/views/widgets/share_card_frame.dart';
import 'package:trovero/features/tutorial/models/app_tip.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_facet_circle.dart';
import 'package:trovero/shared/widgets/app_logo.dart';

/// Como um recurso aparece no app, só para ver.
class TipExample extends StatelessWidget {
  const TipExample({super.key, required this.tip});

  final AppTip tip;

  static const double _iconSize = 84;
  static const double _cardHeight = 360;

  @override
  Widget build(BuildContext context) => switch (tip) {
    AppTip.progress => _progress(context),
    AppTip.receive => _receive(context),
    AppTip.cards => _card(context),
    _ => Center(child: _circle(tip.icon)),
  };

  Widget _circle(IconData icon) => AppFacetCircle(
    icon: icon,
    color: tip.color.base,
    iconColor: tip.color.ink,
    size: _iconSize,
  );

  Category _category(BuildContext context) => Category.create(
    name: context.l10n.tipExampleCategory,
    iconKey: 'movie',
    colorKey: tip.color.name,
  );

  Widget _progress(BuildContext context) {
    final tint = tip.color.tint(context, 0);
    return IgnorePointer(
      child: AppBand(
        color: tint.base,
        facetColor: tint.facet,
        minHeight: ItemBandContent.bandHeightOf(context),
        closed: true,
        child: ItemBandContent(
          item: Item.create(
            name: context.l10n.tipProgressItem,
            categoryId: tip.name,
            statusId: ItemStatus.enjoying.id,
          ).withProgress(context.l10n.tipProgressExample),
          showProgress: true,
          ink: tip.color.inkOnPage(context),
        ),
      ),
    );
  }

  /// Do outro app para o Trovero.
  Widget _receive(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: AppSizes.lg,
    children: [
      _circle(LucideIcons.share2),
      Icon(
        LucideIcons.chevronRight,
        size: 32,
        color: AppColors.of(context).textSecondary,
      ),
      const AppLogo(size: _iconSize),
    ],
  );

  Widget _card(BuildContext context) => SizedBox(
    height: _cardHeight,
    child: ChangeNotifierProvider(
      create: (_) => ShareCardController(),
      child: ShareCardFrame(
        format: ShareCardFormat.story,
        child: ItemCard(
          item: Item.create(
            name: context.l10n.tipExampleItem,
            categoryId: tip.name,
            statusId: ItemStatus.done.id,
          ).withReview(ItemReview(rating: ItemReaction.loved.rating)),
          category: _category(context),
          format: ShareCardFormat.story,
        ),
      ),
    ),
  );
}
