import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/features/journal/views/widgets/journal_reactions.dart';
import 'package:trovero/features/share/controllers/share_card_controller.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/share/views/widgets/share_card_photos.dart';
import 'package:trovero/features/share/views/widgets/share_card_signature.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_facets.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Cartão com o resumo de um ano, nas cores das três categorias com mais concluídos.
/// As medidas são fixas porque ele sempre é desenhado no tamanho do
/// [ShareCardFormat].
class JournalCard extends StatelessWidget {
  const JournalCard({super.key, required this.year, required this.format});

  final JournalYear year;
  final ShareCardFormat format;

  static const int _maxCategories = 3;

  bool get _hasReactions => year.withReaction.isNotEmpty;
  bool get _isStory => format == ShareCardFormat.story;

  /// Onde começam a foto e o painel escuro. No quadrado, a foto fica à direita.
  double get _photoTop => _isStory ? 84 : 0;
  double get _photoLeft => _isStory ? 0 : 206;
  double get _panelTop => switch (_isStory) {
    // Sem as pedras, sobra espaço para a foto.
    true => _hasReactions ? 346 : 440,
    false => _hasReactions ? 180 : 230,
  };

  /// Largura das faces de cor: no topo do cartão em pé e encostadas na foto do
  /// quadrado.
  double get _facetWidth => _isStory ? 40 : 14;

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesController>();
    CategoryColor? colorOf(String? categoryId) => CategoryColor.ofCategory(
      categories.byId(categoryId)?.category.colorKey,
    );
    final colors = [
      for (final (:categoryId, count: _) in year.categories.take(
        _maxCategories,
      ))
        colorOf(categoryId),
    ];
    final others = CategoryColor.basesOf(context, colors.skip(1));
    final band = CategoryColor.bandOf(context, colors.first);
    final facetsLeft =
        (_isStory ? format.size.width : _photoLeft) -
        _facetWidth * others.length;

    return Stack(
      children: [
        Positioned.fill(child: AppFacets([band.base, band.facet])),
        for (final (index, color) in others.indexed)
          Positioned(
            left: facetsLeft + _facetWidth * index,
            right: 0,
            top: 0,
            height: (_isStory ? _photoTop : _panelTop) + AppBand.slant,
            child: ClipPath(
              clipper: const _SideClipper(),
              child: ColoredBox(color: color),
            ),
          ),
        Positioned(
          left: _photoLeft,
          right: 0,
          top: _photoTop,
          // Passa por trás da borda inclinada do painel.
          height: _panelTop + AppBand.slant - _photoTop,
          child: ClipPath(
            clipper: _isStory ? const _BandClipper() : const _SideClipper(),
            child: year.withPhoto.isEmpty
                ? AppFacets(_withoutPhoto(context, colors))
                : ShareCardPhotos(
                    key: ValueKey(format),
                    count: year.withPhoto.length,
                    itemBuilder: (context, index) {
                      final item = year.withPhoto[index];
                      return ColoredBox(
                        color: AppColors.of(context).surface,
                        child: AppPhoto(item.photo!),
                      );
                    },
                  ),
          ),
        ),
        Positioned(
          left: AppSizes.xl,
          top: _isStory ? AppSizes.lg : AppSizes.xl,
          width: facetsLeft - AppSizes.xl,
          height: _isStory ? _photoTop - AppSizes.sm : _panelTop - AppSizes.xl,
          child: _isStory
              ? _storyTitle(context, band.ink)
              : _squareTitle(context, band.ink),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: _panelTop,
          bottom: 0,
          child: ClipPath(
            clipper: const _BandClipper(),
            child: ColoredBox(
              color: AppColors.of(context).background,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.md,
                  AppBand.slant + AppSizes.sm,
                  AppSizes.md,
                  AppSizes.lg,
                ),
                child: _panel(context, categories, colors.first),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// As mesmas cores do topo em outro tom e na ordem contrária, para nenhuma encostar
  /// em si mesma.
  List<Color> _withoutPhoto(BuildContext context, List<CategoryColor?> colors) {
    if (colors.length == 1) {
      final panel = CategoryColor.panelOf(context, colors.single);
      return [panel.base, panel.facet];
    }
    return [
      for (final color in colors.reversed)
        CategoryColor.bandOf(context, color).facet,
    ];
  }

  /// Baixo, para a foto ficar com o espaço.
  Widget _storyTitle(BuildContext context, Color ink) {
    final texts = Theme.of(context).textTheme;
    final count = year.done.length;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.journalCardTitle('${year.year}'),
            style: texts.headlineSmall!.copyWith(color: ink),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 6,
            children: [
              Text('$count', style: texts.displaySmall!.copyWith(color: ink)),
              Text(
                context.l10n.journalDone(count),
                style: texts.titleMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Nome e reação do item da foto. Fica fora dela, para não cobrir nada.
  Widget _photoName(BuildContext context) {
    final index = context.watch<ShareCardController>().photoIndex;
    final item = year.withPhoto[index];
    final style = Theme.of(context).textTheme.titleMedium!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
      child: Row(
        spacing: AppSizes.sm,
        children: [
          if (item.reaction case final reaction?)
            ItemReactionIcon(reaction: reaction, color: style.color!, size: 22),
          Expanded(
            child: AppFittedTitle(
              item.name,
              style: style.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              minFontSize: 13,
              isHeader: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _squareTitle(BuildContext context, Color ink) {
    final texts = Theme.of(context).textTheme;
    final count = year.done.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFittedTitle(
          context.l10n.journalCardTitle('${year.year}'),
          style: texts.headlineSmall!.copyWith(color: ink),
          minFontSize: 20,
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: AppSizes.sm,
              children: [
                Text(
                  '$count',
                  style: texts.displayLarge!.copyWith(
                    fontSize: 104,
                    color: ink,
                  ),
                ),
                Text(
                  context.l10n.journalDone(count),
                  style: texts.titleLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _panel(
    BuildContext context,
    CategoriesController categories,
    CategoryColor? color,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (_isStory && year.withPhoto.isNotEmpty) _photoName(context),
        if (_hasReactions) JournalReactions(year: year, color: color),
        if (_isStory || !_hasReactions)
          for (final (:categoryId, :count) in year.categories.take(
            _isStory ? _maxCategories : 2,
          ))
            _category(context, categories, categoryId, count),
        const ShareCardSignature(),
      ],
    );
  }

  /// Nome, barra e quantidade de uma categoria.
  Widget _category(
    BuildContext context,
    CategoriesController categories,
    String? categoryId,
    int count,
  ) {
    final category = categories.byId(categoryId)?.category;
    final band = CategoryColor.bandOf(
      context,
      CategoryColor.ofCategory(category?.colorKey),
    );
    final style = Theme.of(
      context,
    ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
      child: Row(
        spacing: AppSizes.md,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              category?.name ?? context.l10n.withoutCategory,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: count / year.categories.first.count,
              child: ClipPath(
                clipper: const _BarClipper(),
                child: SizedBox(
                  height: 18,
                  child: AppFacets([band.base, band.facet]),
                ),
              ),
            ),
          ),
          Text('$count', style: style),
        ],
      ),
    );
  }
}

/// Borda de cima inclinada, como nas faixas das listas.
class _BandClipper extends CustomClipper<Path> {
  const _BandClipper();

  @override
  Path getClip(Size size) => AppBand.outline(size, 0);

  @override
  bool shouldReclip(_BandClipper old) => false;
}

/// Lado esquerdo inclinado.
class _SideClipper extends CustomClipper<Path> {
  const _SideClipper();

  static const double _lean = 44;

  @override
  Path getClip(Size size) => Path()
    ..addPolygon([
      const Offset(_lean, 0),
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ], true);

  @override
  bool shouldReclip(_SideClipper old) => false;
}

/// Lado direito inclinado.
class _BarClipper extends CustomClipper<Path> {
  const _BarClipper();

  static const double _lean = 10;

  @override
  Path getClip(Size size) => Path()
    ..addPolygon([
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width - _lean, size.height),
      Offset(0, size.height),
    ], true);

  @override
  bool shouldReclip(_BarClipper old) => false;
}
