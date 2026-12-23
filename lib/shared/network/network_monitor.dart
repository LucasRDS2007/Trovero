import 'package:connectivity_plus/connectivity_plus.dart';

/// Diz se o aparelho está em alguma rede (Wi-Fi, dados...). Estar em uma rede não
/// garante que a internet funciona: isso só se sabe ao tentar.
class NetworkMonitor {
  const NetworkMonitor();

  Future<bool> get isConnected async =>
      _hasNetwork(await Connectivity().checkConnectivity());

  /// Avisa quando a rede cai ou volta.
  Stream<bool> get changes =>
      Connectivity().onConnectivityChanged.map(_hasNetwork).distinct();

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
