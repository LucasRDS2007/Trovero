import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/widgets.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';

/// Estado e ações da tela de criar ou editar uma categoria.
class CategoryFormController extends ChangeNotifier {
  /// Sem [category], cria uma nova.
  CategoryFormController(this._categories, [this._category])
    : name = TextEditingController(text: _category?.name),
      _icon = CategoryIcon.fromKey(_category?.iconKey),
      _color = _category == null
          ? _firstUnusedColor(_categories)
          : CategoryColor.fromKey(_category.colorKey),
      statusNames = [
        for (final status in ItemStatus.defaults)
          TextEditingController(text: _customName(_category, status)),
      ] {
    // A prévia acompanha o nome digitado.
    name.addListener(notifyListeners);
  }

  final CategoriesController _categories;
  final Category? _category;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController name;

  /// Um campo para cada `ItemStatus.defaults`. Vazio vale o nome padrão.
  final List<TextEditingController> statusNames;

  bool get isEditing => _category != null;

  CategoryIcon get icon => _icon;
  CategoryIcon _icon;

  CategoryColor get color => _color;
  CategoryColor _color;

  bool _isSaving = false;

  void selectIcon(CategoryIcon icon) {
    _icon = icon;
    notifyListeners();
  }

  void selectColor(CategoryColor color) {
    _color = color;
    notifyListeners();
  }

  String? validateName(String? value) =>
      (value ?? '').trim().isEmpty ? 'Dê um nome para a categoria.' : null;

  /// Os nomes que vão aparecer, com o padrão no lugar dos vazios.
  List<String> get _effectiveStatusNames => [
    for (final (index, status) in ItemStatus.defaults.indexed)
      switch (statusNames[index].text.trim()) {
        '' => status.name,
        final custom => custom,
      },
  ];

  String? validateStatusName(ItemStatus status) {
    final names = [
      for (final name in _effectiveStatusNames) name.toLowerCase(),
    ];
    final name = names[ItemStatus.defaults.indexOf(status)];
    return names.where((other) => other == name).length > 1
        ? 'Use um nome diferente para cada status.'
        : null;
  }

  /// `null` se a pessoa não mudou nenhum nome.
  List<String>? get _customStatusNames {
    final names = _effectiveStatusNames;
    final defaults = [for (final status in ItemStatus.defaults) status.name];
    return listEquals(names, defaults) ? null : names;
  }

  /// O nome que a categoria dá a [status], se não for o padrão.
  static String? _customName(Category? category, ItemStatus status) {
    final name = status.nameIn(category?.statusNames);
    return name == status.name ? null : name;
  }

  /// Salva e devolve a categoria, ou `null` se falta algo.
  Future<Category?> save() async {
    if (_isSaving || !formKey.currentState!.validate()) return null;
    _isSaving = true;

    final category =
        _category?.edited(
          name: name.text,
          iconKey: _icon.key,
          colorKey: _color.key,
          statusNames: _customStatusNames,
        ) ??
        Category.create(
          name: name.text,
          iconKey: _icon.key,
          colorKey: _color.key,
          statusNames: _customStatusNames,
        );
    try {
      await _categories.save(category);
      return category;
    } finally {
      _isSaving = false;
    }
  }

  /// Sugere uma cor que ainda não está na lista, para variar as faixas.
  static CategoryColor _firstUnusedColor(CategoriesController categories) {
    final used = categories.summaries.map((s) => s.category.colorKey).toSet();
    return CategoryColor.values.firstWhere(
      (color) => !used.contains(color.key),
      orElse: () => CategoryColor.values.first,
    );
  }

  @override
  void dispose() {
    name.dispose();
    for (final statusName in statusNames) {
      statusName.dispose();
    }
    super.dispose();
  }
}
