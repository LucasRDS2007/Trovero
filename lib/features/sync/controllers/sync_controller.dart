import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:trovero/features/sync/controllers/sync_notice_controller.dart';
import 'package:trovero/features/sync/models/sync_repository.dart';
import 'package:trovero/shared/network/network_monitor.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

enum SyncStatus { syncing, synced, waiting }

/// Mantém a nuvem em dia enquanto alguém está na conta: ao abrir o app, ao voltar
/// para ele, quando a rede volta e depois de cada alteração. Se falhar, tenta de
/// novo sozinho.
class SyncController extends ChangeNotifier with WidgetsBindingObserver {
  SyncController(this._repository, this._network, this._notice, this._settings)
    : _isFirstLoad = _repository.needsFirstLoad {
    _repository.changes.addListener(_onChange);
    WidgetsBinding.instance.addObserver(this);
    _networkChanges = _network.changes.listen(_onNetworkChange);
    _checkNetwork();
    sync();
  }

  final SyncRepository _repository;
  final NetworkMonitor _network;
  final SyncNoticeController _notice;
  final SettingsRepository _settings;
  late final StreamSubscription<bool> _networkChanges;

  /// Junta alterações seguidas em um envio só.
  static const Duration _delay = Duration(seconds: 2);
  static const Duration _flushTimeout = Duration(seconds: 8);
  static const Duration _retryDelay = Duration(minutes: 1);

  /// A primeira falha pode ser só um tropeço da rede, e ainda não vira aviso.
  static const Duration _firstRetryDelay = Duration(seconds: 5);

  Timer? _timer;
  bool _isDisposed = false;
  bool _isConnected = true;
  int _failures = 0;

  SyncStatus get status => _status;
  SyncStatus _status = SyncStatus.synced;

  /// Buscando os dados da conta pela primeira vez neste aparelho. Termina quando
  /// todos os registros chegaram; as fotos aparecem depois, uma a uma.
  bool get isFirstLoad => _isFirstLoad;
  bool _isFirstLoad;

  /// Está começando agora e ainda não viu o tutorial.
  bool get isNewcomer =>
      _repository.isAccountEmpty && !_settings.hasSeenTutorial;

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
    final hadPending = pendingCount > 0;
    _setStatus(SyncStatus.syncing);
    try {
      await _repository.sync();
      if (_isFirstLoad) {
        _isFirstLoad = false;
        if (!_isDisposed) notifyListeners();
      }
      await _repository.downloadPhotos();
      _setStatus(SyncStatus.synced);
      _onSuccess(hadPending: hadPending);
      // Algo pode ter mudado durante o envio.
      if (pendingCount > 0) _schedule(_delay);
      await _cleanPhotos();
    } catch (error) {
      // Quase sempre é falta de internet. Nada se perde: continua pendente.
      debugPrint('Sincronização adiada: $error');
      _setStatus(SyncStatus.waiting);
      _failures++;
      _schedule(_failures == 1 ? _firstRetryDelay : _retryDelay);
      _showProblem();
    }
  }

  /// Se falhar, tenta na próxima vez: não atrapalha a pessoa em nada.
  Future<void> _cleanPhotos() async {
    try {
      await _repository.cleanPhotos();
    } catch (error) {
      debugPrint('Limpeza das fotos adiada: $error');
    }
  }

  /// Avisa que salvou só quando havia algo a enviar ou um problema na tela.
  void _onSuccess({required bool hadPending}) {
    _isConnected = true;
    _failures = 0;
    if (_isDisposed) return;
    if (hadPending || _notice.problem != null) _notice.showSaved();
  }

  void _showProblem() {
    if (_isDisposed) return;
    if (!_isConnected) {
      _notice.showProblem(SyncProblem.offline);
    } else if (_failures > 1) {
      _notice.showProblem(SyncProblem.cloudUnreachable);
    }
  }

  Future<void> _checkNetwork() async =>
      _onNetworkChange(await _network.isConnected);

  void _onNetworkChange(bool isConnected) {
    if (_isDisposed || isConnected == _isConnected) return;
    _isConnected = isConnected;
    if (isConnected) {
      // Um envio preso na rede antiga ainda pode falhar: conta como tropeço.
      _failures = 0;
      _schedule(_delay);
    } else {
      _showProblem();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _checkNetwork();
    sync();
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
    _networkChanges.cancel();
    // Depois, porque as telas não podem ser refeitas enquanto uma é fechada.
    Future.microtask(_notice.clear);
    super.dispose();
  }
}
