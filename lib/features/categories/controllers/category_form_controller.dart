import 'package:trovero/l10n/l10n.dart';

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
      _tracksProgress = _category?.tracksProgress ?? false,
      statusNames = [
        for (final status in ItemStatus.defaults)
          TextEditingController(
            text: status.customNameIn(_category?.statusNames),
          ),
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

  /// Os itens guardam onde a pessoa parou.
  bool get tracksProgress => _tracksProgress;
  bool _tracksProgress;

  bool _isSaving = false;

  void selectIcon(CategoryIcon icon) {
    _icon = icon;
    notifyListeners();
  }

  void selectColor(CategoryColor color) {
    _color = color;
    notifyListeners();
  }

  void setTracksProgress(bool value) {
    _tracksProgress = value;
    notifyListeners();
  }

  String? validateName(AppLocalizations l10n, String? value) =>
      (value ?? '').trim().isEmpty ? l10n.categoryNameRequired : null;

  /// Os nomes que vão aparecer, com o padrão no lugar dos vazios.
  List<String> _effectiveStatusNames(AppLocalizations l10n) => [
    for (final (index, status) in ItemStatus.defaults.indexed)
      switch (statusNames[index].text.trim()) {
        '' => status.defaultNameIn(l10n),
        final custom => custom,
      },
  ];

  String? validateStatusName(AppLocalizations l10n, ItemStatus status) {
    final names = [
      for (final name in _effectiveStatusNames(l10n)) name.toLowerCase(),
    ];
    final name = names[ItemStatus.defaults.indexOf(status)];
    return names.where((other) => other == name).length > 1
        ? l10n.statusNamesRepeated
        : null;
  }

  /// Só os nomes que a pessoa mudou; os outros ficam vazios e acompanham o idioma
  /// do app. `null` se ela não mudou nenhum.
  List<String>? _customStatusNames(AppLocalizations l10n) {
    final names = [
      for (final (index, status) in ItemStatus.defaults.indexed)
        switch (statusNames[index].text.trim()) {
          final name when name == status.defaultNameIn(l10n) => '',
          final name => name,
        },
    ];
    return names.every((name) => name.isEmpty) ? null : names;
  }

  /// Salva e devolve a categoria, ou `null` se falta algo.
  Future<Category?> save(AppLocalizations l10n) async {
    if (_isSaving || !formKey.currentState!.validate()) return null;
    _isSaving = true;

    final category =
        _category?.edited(
          name: name.text,
          iconKey: _icon.key,
          colorKey: _color.key,
          statusNames: _customStatusNames(l10n),
          tracksProgress: _tracksProgress,
        ) ??
        Category.create(
          name: name.text,
          iconKey: _icon.key,
          colorKey: _color.key,
          statusNames: _customStatusNames(l10n),
          tracksProgress: _tracksProgress,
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
