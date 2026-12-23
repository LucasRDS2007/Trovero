import 'dart:async';

import 'package:trovero/shared/network/network_monitor.dart';

/// Rede de mentira, que cai e volta quando o teste quiser.
class FakeNetworkMonitor implements NetworkMonitor {
  final StreamController<bool> _changes = StreamController.broadcast();
  bool _isConnected = true;

  @override
  Future<bool> get isConnected async => _isConnected;

  @override
  Stream<bool> get changes => _changes.stream;

  void change({required bool isConnected}) {
    _isConnected = isConnected;
    _changes.add(isConnected);
  }
}
