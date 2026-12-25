import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/features/share/controllers/share_card_controller.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/share/views/widgets/share_card_clippers.dart';
import 'package:trovero/features/share/views/widgets/share_card_signature.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_facets.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Cartão de um item: a foto, o nome e a reação. As observações nunca aparecem, e o
/// comentário, só se a pessoa ligar. As medidas são fixas, como as do
/// [ShareCardFormat].
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.category,
    required this.format,
  });

  final Item item;
  final Category? category;
  final ShareCardFormat format;

  /// Altura da faixa do nome, no cartão em pé.
  static const double _nameHeight = 104;

  /// Onde começa a foto do quadrado, que fica à direita.
  static const double _squarePhotoLeft = 164;

  bool get _isStory => format == ShareCardFormat.story;
  CategoryColor? get _color => CategoryColor.ofCategory(category?.colorKey);

  @override
  Widget build(BuildContext context) {
    final showsComment = context.watch<ShareCardController>().showsComment;
    final comment = showsComment ? item.reviewComment : null;
    final hasReaction = item.reaction != null;
    // A foto fica com todo o espaço que o painel não usa.
    final panelHeight = switch ((_isStory, comment != null)) {
      (true, true) => hasReaction ? 256.0 : 208.0,
      (true, false) => hasReaction ? 176.0 : 128.0,
      (false, true) => hasReaction ? 200.0 : 176.0,
      (false, false) => hasReaction ? 144.0 : 120.0,
    };
    final panelTop = format.size.height - panelHeight;
    final nameTop = _isStory ? panelTop - _nameHeight : 0.0;
    final band = CategoryColor.bandOf(context, _color);

    final photo = _photo(context);
    final name = AppFacets([band.base, band.facet]);

    return Stack(
      children: [
        if (_isStory) ...[
          Positioned.fill(bottom: null, child: _sized(nameTop, photo)),
          Positioned(
            left: 0,
            right: 0,
            top: nameTop,
            height: _nameHeight + AppBand.slant,
            child: ClipPath(
              clipper: const ShareCardBandClipper(),
              child: Stack(
                fit: StackFit.expand,
                children: [name, _name(context, band.ink)],
              ),
            ),
          ),
        ] else ...[
          Positioned.fill(child: name),
          Positioned(
            left: _squarePhotoLeft,
            right: 0,
            top: 0,
            height: panelTop + AppBand.slant,
            child: ClipPath(
              clipper: const ShareCardSideClipper(),
              child: photo,
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: _squarePhotoLeft + AppSizes.xl,
            height: panelTop + AppBand.slant,
            child: _name(context, band.ink),
          ),
        ],
        Positioned(
          left: 0,
          right: 0,
          top: panelTop,
          bottom: 0,
          child: ClipPath(
            clipper: const ShareCardBandClipper(),
            child: ColoredBox(
              color: AppColors.of(context).background,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.xl,
                  AppBand.slant + AppSizes.sm,
                  AppSizes.xl,
                  AppSizes.lg,
                ),
                child: _panel(context, comment),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Passa por trás da borda inclinada da parte de baixo.
  Widget _sized(double height, Widget child) =>
      SizedBox(height: height + AppBand.slant, child: child);

  /// Sem foto, o ícone da categoria em facetas no mesmo tom.
  Widget _photo(BuildContext context) {
    if (item.photo case final photo?) {
      return ColoredBox(
        color: AppColors.of(context).surface,
        child: AppPhoto(photo),
      );
    }
    final panel = CategoryColor.panelOf(context, _color);
    final key = category?.iconKey;
    return Stack(
      fit: StackFit.expand,
      children: [
        AppFacets([panel.base, panel.facet]),
        if (key != null)
          Icon(
            CategoryIcon.fromKey(key).data,
            size: _isStory ? 132 : 72,
            color: panel.ink,
          ),
      ],
    );
  }

  Widget _name(BuildContext context, Color ink) {
    final texts = Theme.of(context).textTheme;
    return Padding(
      // À esquerda, a faixa em pé começa abaixo do corte.
      padding: EdgeInsets.fromLTRB(
        AppSizes.xl,
        _isStory ? AppBand.slant : 0,
        AppSizes.xl,
        0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          AppFittedTitle(
            item.name,
            style: texts.headlineSmall!.copyWith(color: ink),
            maxLines: _isStory ? 2 : 4,
            minFontSize: 16,
            isHeader: false,
          ),
          if (category case final category?)
            Text(
              category.name,
              style: texts.titleSmall!.copyWith(color: ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  Widget _panel(BuildContext context, String? comment) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _howItWas(context),
      if (comment != null)
        Text(
          context.l10n.quoted(comment),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
          maxLines: _isStory ? 3 : 2,
          overflow: TextOverflow.ellipsis,
        ),
      const ShareCardSignature(),
    ],
  );

  /// A reação, com a pedra grande. Sem ela, o status.
  Widget _howItWas(BuildContext context) {
    final reaction = item.reaction;
    final style = Theme.of(context).textTheme.headlineMedium!;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        spacing: AppSizes.md,
        children: [
          if (reaction != null)
            ItemReactionIcon(
              reaction: reaction,
              color: CategoryColor.gemOf(context, _color),
              size: _isStory ? 76 : 54,
              isVivid: true,
            )
          else
            ItemStatusIcon(status: item.status, color: style.color!, size: 28),
          Text(
            reaction?.labelIn(context.l10n) ??
                item.status.nameIn(context.l10n, category?.statusNames),
            style: reaction == null ? style.copyWith(fontSize: 24) : style,
          ),
        ],
      ),
    );
  }
}
