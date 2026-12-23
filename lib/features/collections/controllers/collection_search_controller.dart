import 'package:flutter/widgets.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/shared/utils.dart';

/// Busca na lista de coleções.
class CollectionSearchController extends ChangeNotifier {
  CollectionSearchController(this._collections) {
    query.addListener(notifyListeners);
    _collections.addListener(notifyListeners);
  }

  final CollectionsController _collections;
  final TextEditingController query = TextEditingController();

  bool get isOpen => _isOpen;
  bool _isOpen = false;

  List<CollectionSummary> get results => Utils.buscar(
    _collections.summaries,
    query.text,
    nome: (summary) => summary.collection.name,
    descricao: (summary) => summary.collection.description,
  );

  /// Abre ou fecha o campo. Ao fechar, volta a mostrar todas.
  void toggle() {
    _isOpen = !_isOpen;
    query.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _collections.removeListener(notifyListeners);
    query.dispose();
    super.dispose();
  }
}
