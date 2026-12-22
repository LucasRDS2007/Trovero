/// Status de acompanhamento de um item.
///
/// O item guarda só o [id]. Uma categoria pode dar outros nomes aos três (ver
/// [nameIn]) sem alterar os itens já salvos.
class ItemStatus {
  const ItemStatus._({required this.id, required this.name});

  static const ItemStatus onList = ItemStatus._(id: 'onList', name: 'Na lista');
  static const ItemStatus enjoying = ItemStatus._(
    id: 'enjoying',
    name: 'Curtindo',
  );
  static const ItemStatus done = ItemStatus._(id: 'done', name: 'Concluído');

  static const List<ItemStatus> defaults = [onList, enjoying, done];

  /// Status salvo com este [id]. Se não existir mais, usa Na lista.
  static ItemStatus fromId(String id) =>
      defaults.firstWhere((status) => status.id == id, orElse: () => onList);

  final String id;

  /// Nome padrão, usado também em itens sem categoria.
  final String name;

  /// Nome a mostrar com os [names] da categoria, na ordem de [defaults]. Com
  /// `null`, é o padrão.
  String nameIn(List<String>? names) =>
      names == null ? name : names[defaults.indexOf(this)];
}
