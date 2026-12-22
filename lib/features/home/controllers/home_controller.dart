import 'package:flutter/foundation.dart';

/// Áreas da barra de baixo, na ordem em que aparecem.
enum HomeTab { categories, collections, profile }

/// Guarda qual área do app está aberta.
class HomeController extends ChangeNotifier {
  HomeTab get tab => _tab;
  HomeTab _tab = HomeTab.categories;

  void select(HomeTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }
}
