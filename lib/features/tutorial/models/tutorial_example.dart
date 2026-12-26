import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/models/sync_info.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/utils.dart';

/// Categorias prontas que aparecem ao lado da que a pessoa criou no tutorial, para a
/// lista e as coleções fazerem sentido.
enum TutorialExample {
  books(CategoryIcon.book, CategoryColor.green, [
    ItemStatus.enjoying,
    ItemStatus.onList,
  ]),
  places(CategoryIcon.travel, CategoryColor.orange, [
    ItemStatus.onList,
    ItemStatus.done,
  ]),
  games(CategoryIcon.game, CategoryColor.blue, [
    ItemStatus.onList,
    ItemStatus.enjoying,
  ]);

  const TutorialExample(this.icon, this.color, this.statuses);

  final CategoryIcon icon;
  final CategoryColor color;
  final List<ItemStatus> statuses;

  static const int _count = 2;

  /// Os que não repetem a categoria [created].
  static Iterable<TutorialExample> besides(
    AppLocalizations l10n,
    Category created,
  ) {
    String plain(String name) => Utils.semAcentos(name.trim().toLowerCase());
    return values
        .where((example) => plain(example._nameIn(l10n)) != plain(created.name))
        .take(_count);
  }

  /// Com data antiga, para ficarem depois do que a pessoa cria.
  ({Category category, List<Item> items}) build(AppLocalizations l10n) {
    final date = DateTime.now().toUtc().subtract(Duration(days: index + 1));
    final sync = SyncInfo(createdAt: date, updatedAt: date);
    final category = Category.create(
      name: _nameIn(l10n),
      iconKey: icon.name,
      colorKey: color.name,
    ).withSync(sync);
    return (
      category: category,
      items: [
        for (final (index, name) in _itemsIn(l10n).split('\n').indexed)
          Item.create(
            name: name,
            categoryId: category.id,
            statusId: statuses[index].id,
          ).withSync(sync),
      ],
    );
  }

  String _nameIn(AppLocalizations l10n) => switch (this) {
    books => l10n.tutorialExampleBooks,
    places => l10n.tutorialExamplePlaces,
    games => l10n.tutorialExampleGames,
  };

  /// Um por linha, na ordem de [statuses].
  String _itemsIn(AppLocalizations l10n) => switch (this) {
    books => l10n.tutorialExampleBooksItems,
    places => l10n.tutorialExamplePlacesItems,
    games => l10n.tutorialExampleGamesItems,
  };
}
