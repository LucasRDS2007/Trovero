import 'package:trovero/shared/models/sync_info.dart';

/// Base dos registros salvos: categoria, item e coleção.
abstract class SyncRecord<T> {
  const SyncRecord({required this.id, required this.sync});

  /// UUID criado no próprio celular.
  final String id;
  final SyncInfo sync;

  T withSync(SyncInfo sync);

  Map<String, dynamic> toMap();
}
