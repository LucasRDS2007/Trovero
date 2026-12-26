import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/l10n/l10n.dart';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_link.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/share/models/link_preview_repository.dart';
import 'package:trovero/features/share/models/shared_content.dart';
import 'package:trovero/shared/models/photo.dart';

/// O que a tela de item precisa para abrir: um [item] para editar ou, para um
/// novo, a categoria já escolhida, a coleção em que ele vai entrar ou o que outro
/// app compartilhou.
typedef ItemFormArguments = ({
  Item? item,
  String? categoryId,
  ItemCollection? collection,
  SharedContent? shared,
});

/// Estado e ações da tela de criar ou editar um item.
class ItemFormController extends ChangeNotifier {
  ItemFormController(
    this._items,
    this._previews,
    ItemFormArguments arguments, [
    this._usage = const NoUsageLog(),
  ]) : _item = arguments.item,
       collection = arguments.collection,
       _categoryId = arguments.item?.categoryId ?? arguments.categoryId,
       _status = arguments.item?.status ?? ItemStatus.onList,
       _isWanted = arguments.item?.isWanted ?? false,
       _photo = arguments.item?.photo,
       name = TextEditingController(
         text: arguments.item?.name ?? arguments.shared?.name,
       ),
       description = TextEditingController(
         text: arguments.item?.description ?? arguments.shared?.description,
       ),
       link = TextEditingController(
         text: arguments.item?.link ?? arguments.shared?.link,
       ),
       notes = TextEditingController(text: arguments.item?.notes) {
    // A prévia acompanha o nome digitado.
    name.addListener(notifyListeners);
    if (arguments.shared?.image case final image?) {
      _useTemporary(image);
    }
    if (arguments.shared?.link case final link?) _fillFromLink(link);
  }

  final ItemsController _items;
  final LinkPreviewRepository _previews;
  final UsageLog _usage;
  final Item? _item;

  /// Coleção em que o item novo vai entrar.
  final ItemCollection? collection;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController name;
  final TextEditingController description;
  final TextEditingController link;
  final TextEditingController notes;

  bool get isEditing => _item != null;

  String? get categoryId => _categoryId;
  String? _categoryId;

  ItemStatus get status => _status;
  ItemStatus _status;

  bool get isWanted => _isWanted;
  bool _isWanted;

  /// Só vai para a pasta do app ao salvar.
  Photo? get photo => _photo;
  Photo? _photo;
  bool _photoChanged = false;

  /// Buscando o título e a foto do link compartilhado.
  bool get isFillingFromLink => _isFillingFromLink;
  bool _isFillingFromLink = false;

  /// A foto que veio de outro app ou do link.
  File? _temporaryPhoto;
  bool _isDisposed = false;

  bool _submitted = false;
  bool _isSaving = false;

  /// Só um item de coleção pode ficar sem categoria.
  bool get canSkipCategory =>
      collection != null || (_item?.collectionIds.isNotEmpty ?? false);

  bool get _needsCategory => _categoryId == null && !canSkipCategory;

  /// Texto da opção de ficar sem categoria, se ela existir.
  String? withoutCategoryLabelIn(AppLocalizations l10n) => !canSkipCategory
      ? null
      : collection == null
      ? l10n.onlyInCollection
      : l10n.onlyInNamedCollection(collection!.name);

  /// Aparece depois da primeira tentativa de salvar.
  bool get isMissingCategory => _submitted && _needsCategory;

  /// Completa o item com o que a página do link publica, sem mexer no que a pessoa
  /// já mudou. O título da página costuma ser melhor que o enviado pelo outro app.
  Future<void> _fillFromLink(String link) async {
    final sharedName = name.text;
    _isFillingFromLink = true;
    var hasTitle = false;
    var hasPhoto = false;
    try {
      final preview = await _previews.fetch(link);
      if (_isDisposed || _isSaving) return;
      if (preview == null || !preview.matches(sharedName)) return;
      if (preview.title case final title? when name.text == sharedName) {
        name.text = title;
        hasTitle = true;
      }
      final imageUrl = preview.imageUrl;
      if (imageUrl == null || _photoChanged) return;

      final file = await _previews.downloadImage(imageUrl);
      if (file == null) return;
      if (_isDisposed || _isSaving || _photoChanged) {
        file.deleteSync();
        return;
      }
      _useTemporary(file);
      hasPhoto = true;
    } finally {
      _usage.log(UsageEvent.linkFilled, {'title': hasTitle, 'photo': hasPhoto});
      _isFillingFromLink = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  void _useTemporary(File file) {
    _temporaryPhoto = file;
    selectPhoto((file: file, crop: null));
  }

  void selectCategory(String? id) {
    _categoryId = id;
    notifyListeners();
  }

  void selectStatus(ItemStatus status) {
    _status = status;
    notifyListeners();
  }

  void setWanted(bool value) {
    _isWanted = value;
    notifyListeners();
  }

  void selectPhoto(Photo? photo) {
    _photo = photo;
    _photoChanged = true;
    notifyListeners();
  }

  String? validateName(AppLocalizations l10n, String? value) =>
      (value ?? '').trim().isEmpty ? l10n.itemNameRequired : null;

  String? validateLink(AppLocalizations l10n, String? value) {
    final text = (value ?? '').trim();
    return text.isEmpty || ItemLink.parse(text) != null
        ? null
        : l10n.linkInvalid;
  }

  /// O item salvo, se ele virou Concluído agora.
  Item? get newlyDone => _newlyDone;
  Item? _newlyDone;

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
          link: ItemLink.parse(link.text),
          isWanted: _isWanted,
        ) ??
        Item.create(
          name: name.text,
          categoryId: _categoryId,
          statusId: _status.id,
          description: description.text,
          notes: notes.text,
          link: ItemLink.parse(link.text),
          isWanted: _isWanted,
          collectionIds: [?collection?.id],
        );
    try {
      await (_photoChanged ? _items.setPhoto(item, _photo) : _items.save(item));
      if (_status == ItemStatus.done && _item?.status != ItemStatus.done) {
        _newlyDone = _items.byId(item.id);
      }
      return true;
    } finally {
      _isSaving = false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    // Ao salvar, a foto já foi copiada para a pasta do app.
    if (_temporaryPhoto case final file? when file.existsSync()) {
      file.deleteSync();
    }
    name.dispose();
    description.dispose();
    link.dispose();
    notes.dispose();
    super.dispose();
  }
}
