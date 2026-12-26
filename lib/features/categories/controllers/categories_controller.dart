import 'package:flutter/foundation.dart' hide Category;
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';

/// Categorias do usuário, sempre em dia com o que está salvo.
class CategoriesController extends ChangeNotifier {
  CategoriesController(
    this._categories,
    this._items, [
    this._usage = const NoUsageLog(),
  ]) {
    _changes = Listenable.merge([_categories.changes, _items.changes])
      ..addListener(_reload);
    _load();
  }

  final CategoryRepository _categories;
  final ItemRepository _items;
  final UsageLog _usage;
  late final Listenable _changes;

  /// Das mais recentes para as mais antigas.
  List<CategorySummary> get summaries => _summaries;
  List<CategorySummary> _summaries = const [];

  /// Com uma categoria só, um item novo já vai para ela: não há o que escolher.
  String? get onlyCategoryId =>
      _summaries.length == 1 ? _summaries.single.category.id : null;

  CategorySummary? byId(String? id) {
    for (final summary in _summaries) {
      if (summary.category.id == id) return summary;
    }
    return null;
  }

  /// Cor da categoria do item, ou `null` se ele não tem uma.
  CategoryColor? colorOf(Item item) =>
      CategoryColor.ofCategory(byId(item.categoryId)?.category.colorKey);

  /// Cor da categoria com mais itens concluídos em [year].
  CategoryColor? mainColorOf(JournalYear year) => CategoryColor.ofCategory(
    byId(year.categories.firstOrNull?.categoryId)?.category.colorKey,
  );

  Future<void> save(Category category) {
    if (byId(category.id) == null) {
      _usage.log(UsageEvent.categoryCreated, {
        'icon': CategoryIcon.fromKey(category.iconKey),
        'color': CategoryColor.fromKey(category.colorKey),
        'own_statuses': category.statusNames != null,
        'progress': category.tracksProgress,
      });
    }
    return _categories.save(category);
  }

  /// Exclui a categoria e os itens dela.
  Future<void> delete(CategorySummary summary) async {
    await _items.deleteAll(summary.items);
    await _categories.deleteAll([summary.category]);
    _usage.log(UsageEvent.categoryDeleted, {
      'item_count': UsageLog.rangeOf(summary.items.length),
    });
  }

  void _reload() {
    _load();
    notifyListeners();
  }

  void _load() {
    final itemsByCategory = <String?, List<Item>>{};
    for (final item in _items.getAll()) {
      itemsByCategory.putIfAbsent(item.categoryId, () => []).add(item);
    }
    _summaries = [
      for (final category in _categories.getAll())
        CategorySummary(
          category: category,
          items: itemsByCategory[category.id] ?? const [],
        ),
    ];
  }

  @override
  void dispose() {
    _changes.removeListener(_reload);
    super.dispose();
  }
}
