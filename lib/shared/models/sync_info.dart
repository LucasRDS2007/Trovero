/// Dados que a sincronização vai precisar. Todo registro carrega um.
class SyncInfo {
  const SyncInfo({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.isPending = true,
  });

  /// Para um registro criado agora.
  factory SyncInfo.now() {
    final now = DateTime.now().toUtc();
    return SyncInfo(createdAt: now, updatedAt: now);
  }

  factory SyncInfo.fromMap(Map<dynamic, dynamic> map) {
    final deletedAt = map['deletedAt'] as String?;
    return SyncInfo(
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      deletedAt: deletedAt == null ? null : DateTime.parse(deletedAt),
      isPending: map['isPending'] as bool,
    );
  }

  final DateTime createdAt;
  final DateTime updatedAt;

  /// Quando foi excluído. O registro some do app, mas continua salvo para
  /// avisar a nuvem.
  final DateTime? deletedAt;

  /// Ainda não foi enviado para a nuvem.
  final bool isPending;

  bool get isDeleted => deletedAt != null;

  /// Cópia marcada como alterada agora.
  SyncInfo touched() => SyncInfo(
    createdAt: createdAt,
    updatedAt: DateTime.now().toUtc(),
    deletedAt: deletedAt,
  );

  /// Cópia marcada como excluída agora.
  SyncInfo deleted() {
    final now = DateTime.now().toUtc();
    return SyncInfo(createdAt: createdAt, updatedAt: now, deletedAt: now);
  }

  Map<String, dynamic> toMap() => {
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'deletedAt': deletedAt?.toIso8601String(),
    'isPending': isPending,
  };
}
