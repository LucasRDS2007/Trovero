import 'package:flutter/widgets.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/models/photo.dart';

/// O que a tela de item precisa para abrir: um [item] para editar, ou a
/// categoria já escolhida para um novo.
typedef ItemFormArguments = ({Item? item, String? categoryId});

/// Estado e ações da tela de criar ou editar um item.
class ItemFormController extends ChangeNotifier {
  ItemFormController(this._items, ItemFormArguments arguments)
    : _item = arguments.item,
      _categoryId = arguments.item?.categoryId ?? arguments.categoryId,
      _status = arguments.item?.status ?? ItemStatus.onList,
      _photo = arguments.item?.photo,
      name = TextEditingController(text: arguments.item?.name),
      description = TextEditingController(text: arguments.item?.description),
      notes = TextEditingController(text: arguments.item?.notes) {
    // A prévia acompanha o nome digitado.
    name.addListener(notifyListeners);
  }

  final ItemsController _items;
  final Item? _item;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController name;
  final TextEditingController description;
  final TextEditingController notes;

  bool get isEditing => _item != null;

  String? get categoryId => _categoryId;
  String? _categoryId;

  ItemStatus get status => _status;
  ItemStatus _status;

  /// Só vai para a pasta do app ao salvar.
  Photo? get photo => _photo;
  Photo? _photo;
  bool _photoChanged = false;

  bool _submitted = false;
  bool _isSaving = false;

  /// Só um item que já está em uma coleção pode ficar sem categoria.
  bool get _needsCategory =>
      _categoryId == null && (_item?.collectionIds.isEmpty ?? true);

  /// Aparece depois da primeira tentativa de salvar.
  String? get categoryError =>
      _submitted && _needsCategory ? 'Escolha uma categoria.' : null;

  void selectCategory(String id) {
    _categoryId = id;
    notifyListeners();
  }

  void selectStatus(ItemStatus status) {
    _status = status;
    notifyListeners();
  }

  void selectPhoto(Photo? photo) {
    _photo = photo;
    _photoChanged = true;
    notifyListeners();
  }

  String? validateName(String? value) =>
      (value ?? '').trim().isEmpty ? 'Dê um nome para o item.' : null;

  /// Salva o item. Retorna `true` se deu certo.
  Future<bool> save() async {
    if (_isSaving) return false;
    _submitted = true;
    notifyListeners();
    if (!formKey.currentState!.validate() || _needsCategory) return false;
    _isSaving = true;

    final item =
        _item?.edited(
          name: name.text,
          categoryId: _categoryId,
          statusId: _status.id,
          description: description.text,
          notes: notes.text,
        ) ??
        Item.create(
          name: name.text,
          categoryId: _categoryId,
          statusId: _status.id,
          description: description.text,
          notes: notes.text,
        );
    try {
      await (_photoChanged ? _items.setPhoto(item, _photo) : _items.save(item));
      return true;
    } finally {
      _isSaving = false;
    }
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    notes.dispose();
    super.dispose();
  }
}
