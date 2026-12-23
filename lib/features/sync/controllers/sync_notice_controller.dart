import 'dart:async';

import 'package:flutter/foundation.dart';

enum SyncProblem { offline, cloudUnreachable }

/// O que o app avisa sobre a nuvem, em qualquer tela. Quem decide é o
/// `SyncController`; quem mostra é o `SyncNotices`.
class SyncNoticeController extends ChangeNotifier {
  static const Duration _savedDuration = Duration(milliseconds: 2500);

  Timer? _timer;
  bool _isDisposed = false;

  /// Fica na tela até ser resolvido.
  SyncProblem? get problem => _problem;
  SyncProblem? _problem;

  /// Acabou de salvar na nuvem. Some sozinho.
  bool get isSavedVisible => _isSavedVisible;
  bool _isSavedVisible = false;

  void showProblem(SyncProblem problem) => _update(problem, saved: false);

  void showSaved() {
    _update(null, saved: true);
    _timer = Timer(_savedDuration, clear);
  }

  void clear() => _update(null, saved: false);

  void _update(SyncProblem? problem, {required bool saved}) {
    if (_isDisposed) return;
    _timer?.cancel();
    if (_problem == problem && _isSavedVisible == saved) return;
    _problem = problem;
    _isSavedVisible = saved;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
