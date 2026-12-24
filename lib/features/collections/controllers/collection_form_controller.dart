import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// Estado e ações da tela de criar ou editar uma coleção.
class CollectionFormController extends ChangeNotifier {
  /// Sem [_summary], cria uma nova.
  CollectionFormController(this._collections, [this._summary])
    : _photo = _summary?.collection.photo,
      name = TextEditingController(text: _summary?.collection.name),
      description = TextEditingController(
        text: _summary?.collection.description,
      ) {
    // A prévia acompanha o nome digitado.
    name.addListener(notifyListeners);
  }

  final CollectionsController _collections;
  final CollectionSummary? _summary;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController name;
  final TextEditingController description;

  bool get isEditing => _summary != null;

  /// Para a prévia.
  int get itemCount => _summary?.items.length ?? 0;

  /// Ver `CollectionSummary.mainColors`.
  List<CategoryColor?> mainColors(CategoryColor? Function(Item item) colorOf) =>
      _summary?.mainColors(colorOf) ?? const [];

  /// Só vai para a pasta do app ao salvar.
  Photo? get photo => _photo;
  Photo? _photo;
  bool _photoChanged = false;

  bool _isSaving = false;

  void selectPhoto(Photo? photo) {
    _photo = photo;
    _photoChanged = true;
    notifyListeners();
  }

  String? validateName(AppLocalizations l10n, String? value) =>
      (value ?? '').trim().isEmpty ? l10n.collectionNameRequired : null;

  /// Salva e devolve a coleção, ou `null` se falta algo.
  Future<ItemCollection?> save() async {
    if (_isSaving || !formKey.currentState!.validate()) return null;
    _isSaving = true;

    final collection =
        _summary?.collection.edited(
          name: name.text,
          description: description.text,
        ) ??
        ItemCollection.create(name: name.text, description: description.text);
    try {
      await (_photoChanged
          ? _collections.setCover(collection, _photo)
          : _collections.save(collection));
      return collection;
    } finally {
      _isSaving = false;
    }
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    super.dispose();
  }
}
