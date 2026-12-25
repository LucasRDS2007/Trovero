import 'package:flutter/foundation.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/journal/models/journal.dart';

/// O ano aberto na tela Suas joias, sempre em dia com os itens.
class JournalController extends ChangeNotifier {
  JournalController(this._items) : _journal = Journal(_items.items) {
    _items.addListener(_reload);
  }

  final ItemsController _items;

  Journal get journal => _journal;
  Journal _journal;

  /// O ano escolhido. Se ele deixar de ter itens, volta ao atual.
  JournalYear get year => _journal.of(_years[_index]);
  late int _year = _journal.currentYear;

  List<int> get _years => _journal.years;
  int get _index {
    final index = _years.indexOf(_year);
    return index < 0 ? _years.indexOf(_journal.currentYear) : index;
  }

  bool get isCurrentYear => _years[_index] == _journal.currentYear;
  bool get hasPrevious => _index > 0;
  bool get hasNext => _index < _years.length - 1;

  void previous() => _select(_index - 1);
  void next() => _select(_index + 1);

  void _select(int index) {
    _year = _years[index];
    notifyListeners();
  }

  void _reload() {
    _journal = Journal(_items.items);
    notifyListeners();
  }

  @override
  void dispose() {
    _items.removeListener(_reload);
    super.dispose();
  }
}
