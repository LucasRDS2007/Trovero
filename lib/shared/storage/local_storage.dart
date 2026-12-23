import 'dart:typed_data';

import 'package:hive_ce_flutter/hive_flutter.dart';

/// Caixas do Hive, abertas uma vez no `Initializer`. Só os repositórios usam
/// esta classe.
class LocalStorage {
  LocalStorage._();

  static final LocalStorage instance = LocalStorage._();

  late Box<Map<dynamic, dynamic>> categories;
  late Box<Map<dynamic, dynamic>> items;
  late Box<Map<dynamic, dynamic>> collections;

  /// Preferências do aparelho, em pares de nome e valor.
  late Box<dynamic> settings;

  /// Abre as caixas. Com [inMemory], nada vai para o disco (testes).
  Future<void> load({bool inMemory = false}) async {
    if (!inMemory) await Hive.initFlutter();

    Future<Box<T>> open<T>(String name) =>
        Hive.openBox(name, bytes: inMemory ? Uint8List(0) : null);

    categories = await open('categories');
    items = await open('items');
    collections = await open('collections');
    settings = await open('settings');
  }

  /// Apaga categorias, itens e coleções do aparelho. As preferências ficam.
  Future<void> clearRecords() =>
      Future.wait([categories.clear(), items.clear(), collections.clear()]);
}
