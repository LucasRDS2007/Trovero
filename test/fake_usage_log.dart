import 'package:trovero/shared/firebase/usage_log.dart';

/// Guarda o que seria enviado ao Firebase.
class FakeUsageLog extends UsageLog {
  final List<(String, Map<String, Object>)> sent = [];

  @override
  bool get isAvailable => true;

  @override
  void send(String name, Map<String, Object> parameters) =>
      sent.add((name, parameters));
}
