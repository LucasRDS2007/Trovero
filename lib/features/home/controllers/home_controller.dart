import 'package:flutter/foundation.dart';
import 'package:trovero/shared/firebase/usage_log.dart';

/// Áreas da barra de baixo, na ordem em que aparecem.
enum HomeTab { categories, collections, profile }

/// Guarda qual área do app está aberta.
class HomeController extends ChangeNotifier {
  HomeController([this._usage = const NoUsageLog()]);

  final UsageLog _usage;

  HomeTab get tab => _tab;
  HomeTab _tab = HomeTab.categories;

  void select(HomeTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    _usage.screen('/home/${tab.name}');
    notifyListeners();
  }
}
