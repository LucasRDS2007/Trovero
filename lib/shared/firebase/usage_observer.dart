import 'package:flutter/widgets.dart';
import 'package:trovero/shared/firebase/usage_log.dart';

/// Registra as telas abertas, pelo nome da rota. Os painéis e avisos não contam.
class UsageObserver extends NavigatorObserver {
  UsageObserver(this._usage);

  final UsageLog _usage;

  void _log(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (route is PageRoute && name != null) _usage.screen(name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _log(previousRoute);
  }
}
