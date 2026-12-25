import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/share/views/widgets/share_card_clippers.dart';
import 'package:trovero/features/share/views/widgets/share_card_signature.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_facets.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Cartão de uma coleção: a capa, o nome e os primeiros itens, em faixas. As medidas
/// são fixas, como as do [ShareCardFormat].
class CollectionCard extends StatelessWidget {
  const CollectionCard({
    super.key,
    required this.summary,
    required this.format,
  });

  final CollectionSummary summary;
  final ShareCardFormat format;

  static const double _panelHeight = 78;
  static const double _nameHeight = 100;

  /// Largura das faces das outras cores.
  static const double _facetWidth = 30;

  /// Onde começa a foto do quadrado, que fica à direita.
  static const double _squarePhotoLeft = 190;

  bool get _isStory => format == ShareCardFormat.story;
  bool get _hasPhoto => summary.collection.photo != null;
  double get _itemHeight => _isStory ? 48 : 44;

  /// Sem foto, sobra espaço para mais itens.
  int get _maxItems => switch (_isStory) {
    true => _hasPhoto ? 5 : 7,
    false => 3,
  };

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesController>();
    final colors = summary.mainColors(categories.colorOf);
    final shown = summary.items.take(_maxItems).toList();
    final more = summary.items.length - shown.length;

    final panelTop = format.size.height - _panelHeight;
    final itemsTop = panelTop - shown.length * _itemHeight;
    // Em pé, a foto fica com todo o espaço acima do nome.
    final nameTop = _isStory && _hasPhoto ? itemsTop - _nameHeight : 0.0;

    var previous = CategoryColor.mainBandOf(context, colors);
    final bands = [
      for (final item in shown)
        previous = CategoryColor.mainBandOf(context, [
          categories.colorOf(item),
        ], previous: previous),
    ];

    return Stack(
      children: [
        if (nameTop > 0) _photo(context, height: nameTop + AppBand.slant),
        _slab(
          top: nameTop,
          height: itemsTop - nameTop + AppBand.slant,
          // Encostada no alto do cartão, não tem borda inclinada.
          index: nameTop > 0 ? 0 : null,
          child: _name(context, colors),
        ),
        for (final (index, item) in shown.indexed)
          _slab(
            top: itemsTop + _itemHeight * index,
            height: _itemHeight + AppBand.slant,
            index: index,
            child: _item(context, item, bands[index]),
          ),
        _slab(
          top: panelTop,
          height: _panelHeight,
          index: shown.length,
          child: _panel(context, more),
        ),
      ],
    );
  }

  Widget _slab({
    required double top,
    required double height,
    required int? index,
    required Widget child,
  }) => Positioned(
    left: 0,
    right: 0,
    top: top,
    height: height,
    child: index == null
        ? child
        : ClipPath(clipper: ShareCardBandClipper(index), child: child),
  );

  Widget _photo(BuildContext context, {double left = 0, double? height}) =>
      Positioned(
        left: left,
        right: 0,
        top: 0,
        bottom: height == null ? 0 : null,
        height: height,
        child: ClipPath(
          clipper: left > 0 ? const ShareCardSideClipper() : null,
          child: ColoredBox(
            color: AppColors.of(context).surface,
            child: AppPhoto(summary.collection.photo!),
          ),
        ),
      );

  /// O nome e a quantidade sobre a cor principal, com as outras cores à direita.
  Widget _name(BuildContext context, List<CategoryColor?> colors) {
    final texts = Theme.of(context).textTheme;
    final band = CategoryColor.mainBandOf(context, colors);
    final others = CategoryColor.basesOf(context, colors.skip(1));
    final hasPhotoBeside = !_isStory && _hasPhoto;
    final right = hasPhotoBeside
        ? _squarePhotoLeft - _facetWidth * others.length
        : format.size.width - _facetWidth * (others.length + 1);

    return Stack(
      children: [
        Positioned.fill(child: AppFacets([band.base, band.facet])),
        for (final (index, color) in others.indexed)
          Positioned(
            left: right + _facetWidth * index,
            right: 0,
            top: 0,
            bottom: 0,
            child: ClipPath(
              clipper: const ShareCardSideClipper(),
              child: ColoredBox(color: color),
            ),
          ),
        if (hasPhotoBeside) _photo(context, left: _squarePhotoLeft),
        Positioned(
          left: AppSizes.xl,
          // À esquerda, a faixa embaixo da foto começa abaixo do corte.
          top: _isStory && _hasPhoto ? AppBand.slant : 0,
          bottom: 0,
          width: right - AppSizes.sm,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              AppFittedTitle(
                summary.collection.name,
                style:
                    (_isStory && !_hasPhoto
                            ? texts.displaySmall!
                            : texts.headlineSmall!)
                        .copyWith(color: band.ink),
                maxLines: _isStory && _hasPhoto ? 2 : 3,
                minFontSize: 16,
                isHeader: false,
              ),
              Text(
                context.l10n.itemCount(summary.items.length),
                style: texts.titleSmall!.copyWith(color: band.ink),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _item(BuildContext context, Item item, BandColors band) => ColoredBox(
    color: band.base,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Row(
        spacing: AppSizes.sm,
        children: [
          Expanded(
            child: Text(
              item.name,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: band.ink,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (item.reaction case final reaction?)
            ItemReactionIcon(reaction: reaction, color: band.ink)
          else
            ItemStatusIcon(status: item.status, color: band.ink),
        ],
      ),
    ),
  );

  Widget _panel(BuildContext context, int more) => ColoredBox(
    color: AppColors.of(context).background,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.xl,
        AppBand.slant,
        AppSizes.xl,
        AppSizes.sm,
      ),
      child: Row(
        mainAxisAlignment: more > 0
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.center,
        children: [
          if (more > 0)
            Text(
              context.l10n.collectionCardMore(more),
              style: Theme.of(
                context,
              ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600),
            ),
          const ShareCardSignature(),
        ],
      ),
    ),
  );
}
