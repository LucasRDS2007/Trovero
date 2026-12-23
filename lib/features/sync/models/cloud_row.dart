/// Converte um registro do app para uma linha do banco, e de volta.
///
/// Os nomes são os mesmos, mudando só o formato (`iconKey` e `icon_key`), e os
/// dados de `sync` viram colunas.
class CloudRow {
  const CloudRow._();

  static const Set<String> _syncColumns = {
    'created_at',
    'updated_at',
    'deleted_at',
  };
  static const Set<String> _cloudOnly = {'user_id', 'synced_at'};

  static Map<String, dynamic> fromRecord(
    Map<String, dynamic> record,
    String userId,
  ) {
    final sync = record['sync'] as Map<String, dynamic>;
    return {
      'user_id': userId,
      for (final MapEntry(:key, :value) in record.entries)
        if (key != 'sync') _toColumn(key): value,
      for (final column in _syncColumns) column: sync[_toField(column)],
    };
  }

  static Map<String, dynamic> toRecord(Map<String, dynamic> row) => {
    for (final MapEntry(:key, :value) in row.entries)
      if (!_syncColumns.contains(key) && !_cloudOnly.contains(key))
        _toField(key): value,
    'sync': {
      for (final column in _syncColumns) _toField(column): row[column],
      'isPending': false,
    },
  };

  static String _toColumn(String field) => field.replaceAllMapped(
    RegExp('[A-Z]'),
    (match) => '_${match[0]!.toLowerCase()}',
  );

  static String _toField(String column) => column.replaceAllMapped(
    RegExp('_([a-z])'),
    (match) => match[1]!.toUpperCase(),
  );
}
