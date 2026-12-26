import 'dart:async';

import 'package:flutter/material.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/categories/views/category_page.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/collections/views/add_items_page.dart';
import 'package:trovero/features/collections/views/collection_form_page.dart';
import 'package:trovero/features/collections/views/collection_page.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/tutorial/models/training_records.dart';
import 'package:trovero/features/tutorial/models/tutorial_step.dart';
import 'package:trovero/l10n/l10n.dart';

/// Descobre o próximo passo pelo que já foi criado e pela tela aberta. Assim, quem
/// volta ou se adianta nunca fica perdido.
class TutorialController extends ChangeNotifier {
  TutorialController(
    this._categories,
    this._items,
    this._collections,
    this._home,
    this._records,
    this._l10n, [
    this._usage = const NoUsageLog(),
  ]) {
    _usage.log(UsageEvent.tutorialStarted);
    _app.addListener(_update);
    _routes = _RouteObserver(() => scheduleMicrotask(_update));
  }

  final CategoriesController _categories;
  final ItemsController _items;
  final CollectionsController _collections;
  final HomeController _home;
  final TrainingRecords _records;
  final AppLocalizations _l10n;
  final UsageLog _usage;
  late final Listenable _app = Listenable.merge([
    _categories,
    _items,
    _collections,
    _home,
  ]);

  /// Acompanha as telas abertas no treino.
  NavigatorObserver get observer => _routes;
  late final _RouteObserver _routes;

  TutorialStep get step => _step;
  TutorialStep _step = TutorialStep.createCategory;

  ItemStatus? _firstStatus;
  bool _hasChosenStatus = false;
  bool _isDisposed = false;

  // As listas começam pelo mais recente; o tutorial segue o primeiro criado pela
  // pessoa, sem contar os exemplos.
  Category? get _category => _item == null
      ? _categories.summaries
            .map((summary) => summary.category)
            .where((category) => !_records.isExample(category))
            .lastOrNull
      : _categories.byId(_item!.categoryId)?.category;
  Item? get _item =>
      _items.items.where((item) => !_records.isExample(item)).lastOrNull;
  ItemCollection? get _collection =>
      _collections.summaries.lastOrNull?.collection;

  /// O item que a pessoa criou primeiro, o que o tutorial acompanha.
  String? get itemId => _item?.id;

  /// A pessoa chegou ao fim ou saiu no meio.
  void logLeft({required bool keeps}) => _step == TutorialStep.done
      ? _usage.log(UsageEvent.tutorialFinished, {'kept': keeps})
      : _usage.log(UsageEvent.tutorialSkipped, {'step': _step});

  /// Já há algo da pessoa a perder.
  bool get hasCreated => _category != null;

  Iterable<Item> get _collected =>
      _items.items.where((item) => item.collectionIds.isNotEmpty);

  /// Categorias que já têm itens na coleção.
  Iterable<String?> get collectedCategoryIds =>
      _collected.map((item) => item.categoryId);

  /// Quantos itens faltam na coleção. Com um só, ela não mostra para que serve.
  int get missingItems => _collectionSize - _collected.length;
  static const int _collectionSize = 2;

  /// Tela de cima, ou `null` com um painel aberto sobre ela.
  Route<dynamic>? get openRoute =>
      _routes.routes.lastOrNull is PageRoute ? _routes.routes.last : null;

  /// Id da faixa que a pessoa deve tocar.
  String? get bandId => switch (_step) {
    TutorialStep.openCategory || TutorialStep.openItemCategory => _category?.id,
    TutorialStep.openCollection => _collection?.id,
    _ => null,
  };

  /// Nome do que a pessoa deve tocar.
  String get name =>
      switch (_step) {
        TutorialStep.openCategory ||
        TutorialStep.openItemCategory => _category?.name,
        TutorialStep.openCollection => _collection?.name,
        _ => null,
      } ??
      '';

  void _update() {
    if (_isDisposed) return;
    final status = _item?.status;
    _firstStatus ??= status;
    _hasChosenStatus |= status != _firstStatus;
    _addExamples();

    final step = _findStep();
    if (step != _step) {
      _step = step;
      _usage.log(UsageEvent.tutorialStep, {'step': step});
    }
    // Também quando só a tela muda: o destaque depende dela.
    notifyListeners();
  }

  /// Assim que a primeira categoria aparece na tela inicial, para a lista não ficar
  /// só com ela.
  void _addExamples() {
    final category = _category;
    if (category == null ||
        _routes.routes.lastOrNull?.settings.name != HomePage.route) {
      return;
    }
    unawaited(_records.addExamples(_l10n, category));
  }

  TutorialStep _findStep() {
    if (_routes.routes.lastOrNull is PopupRoute) return _step;

    final page = _routes.routes.lastOrNull?.settings.name;
    return switch (page) {
      CategoryFormPage.route => TutorialStep.fillCategory,
      ItemFormPage.route => TutorialStep.fillItem,
      CollectionFormPage.route => TutorialStep.fillCollection,
      AddItemsPage.route =>
        _collected.isEmpty ? TutorialStep.pickItem : TutorialStep.pickAnother,
      HomePage.route ||
      CategoryPage.route ||
      CollectionPage.route => _nextFrom(page!),
      // Outra tela, como a de ajustar a foto: o passo continua o mesmo.
      _ => _step,
    };
  }

  String? get _openCategoryId =>
      switch (_routes.routes.lastOrNull?.settings.arguments) {
        CategorySummary(:final category) => category.id,
        _ => null,
      };

  TutorialStep _nextFrom(String page) {
    if (_category == null) return TutorialStep.createCategory;
    if (_item == null) {
      return page == CategoryPage.route
          ? TutorialStep.addItem
          : TutorialStep.openCategory;
    }
    if (!_hasChosenStatus) {
      if (page == HomePage.route) return TutorialStep.openItemCategory;
      // No formulário, a pessoa pode ter posto o item em outra categoria.
      return _openCategoryId == _item!.categoryId
          ? TutorialStep.chooseStatus
          : TutorialStep.backToCategories;
    }
    if (missingItems <= 0) return TutorialStep.done;
    if (page == CollectionPage.route) {
      return _collected.isEmpty
          ? TutorialStep.addToCollection
          : TutorialStep.addAnother;
    }
    if (page != HomePage.route || _home.tab != HomeTab.collections) {
      return TutorialStep.openCollections;
    }
    return _collection == null
        ? TutorialStep.createCollection
        : TutorialStep.openCollection;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _app.removeListener(_update);
    super.dispose();
  }
}

class _RouteObserver extends NavigatorObserver {
  _RouteObserver(this._onChange);

  final VoidCallback _onChange;

  /// As telas e os painéis abertos, do primeiro ao de cima.
  final List<Route<dynamic>> routes = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.add(route);
    _onChange();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.remove(route);
    _onChange();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.remove(route);
    _onChange();
  }
}
