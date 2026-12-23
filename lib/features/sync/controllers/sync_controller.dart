import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:trovero/features/sync/models/sync_repository.dart';

enum SyncStatus { syncing, synced, waiting }

/// Mantém a nuvem em dia enquanto alguém está na conta: ao abrir o app, ao voltar
/// para ele e depois de cada alteração. Se falhar, tenta de novo sozinho.
class SyncController extends ChangeNotifier with WidgetsBindingObserver {
  SyncController(this._repository) : _isFirstLoad = _repository.needsFirstLoad {
    _repository.changes.addListener(_onChange);
    WidgetsBinding.instance.addObserver(this);
    sync();
  }

  final SyncRepository _repository;

  /// Junta alterações seguidas em um envio só.
  static const Duration _delay = Duration(seconds: 2);
  static const Duration _flushTimeout = Duration(seconds: 8);
  static const Duration _retryDelay = Duration(minutes: 1);

  Timer? _timer;
  bool _isDisposed = false;

  SyncStatus get status => _status;
  SyncStatus _status = SyncStatus.synced;

  /// Buscando os dados da conta pela primeira vez neste aparelho. Termina quando
  /// todos os registros chegaram; as fotos aparecem depois, uma a uma.
  bool get isFirstLoad => _isFirstLoad;
  bool _isFirstLoad;

  int get pendingCount => _repository.pendingCount;

  /// Se já houver uma sincronização em andamento, espera por ela.
  Future<void> sync() =>
      _running ??= _sync().whenComplete(() => _running = null);
  Future<void>? _running;

  /// Tenta enviar o que falta, sem esperar demais. Retorna quantas alterações
  /// ficaram para trás.
  Future<int> flush() async {
    if (pendingCount > 0) {
      await sync().timeout(_flushTimeout, onTimeout: () {});
    }
    return pendingCount;
  }

  Future<void> _sync() async {
    if (_isDisposed) return;
    _timer?.cancel();
    _setStatus(SyncStatus.syncing);
    try {
      await _repository.sync();
      if (_isFirstLoad) {
        _isFirstLoad = false;
        if (!_isDisposed) notifyListeners();
      }
      await _repository.downloadPhotos();
      _setStatus(SyncStatus.synced);
      // Algo pode ter mudado durante o envio.
      if (pendingCount > 0) _schedule(_delay);
    } catch (error) {
      // Quase sempre é falta de internet. Nada se perde: continua pendente.
      debugPrint('Sincronização adiada: $error');
      _setStatus(SyncStatus.waiting);
      _schedule(_retryDelay);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) sync();
  }

  void _onChange() {
    // O que acabou de chegar da nuvem também avisa, mas não fica pendente.
    if (_status != SyncStatus.syncing && pendingCount > 0) _schedule(_delay);
    notifyListeners();
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    if (!_isDisposed) _timer = Timer(delay, sync);
  }

  void _setStatus(SyncStatus status) {
    _status = status;
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _repository.changes.removeListener(_onChange);
    super.dispose();
  }
}
