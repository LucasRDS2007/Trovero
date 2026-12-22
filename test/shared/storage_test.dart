import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/storage/local_storage.dart';

void main() {
  test('Os dados continuam salvos depois de fechar o app', () async {
    final folder = await Directory.systemTemp.createTemp('trovero_test');
    addTearDown(() async {
      await Hive.close();
      await folder.delete(recursive: true);
    });

    Future<void> openApp() async {
      Hive.init(folder.path);
      final storage = LocalStorage.instance;
      storage.categories = await Hive.openBox('categories');
      storage.items = await Hive.openBox('items');
    }

    await openApp();
    final books = Category.create(
      name: 'Livros',
      iconKey: 'book',
      colorKey: 'blue',
    );
    final games = Category.create(
      name: 'Jogos',
      iconKey: 'game',
      colorKey: 'purple',
    );
    await CategoryRepository().save(books);
    await CategoryRepository().save(games);
    await CategoryRepository().deleteAll([games]);
    await ItemRepository().save(
      Item.create(
        name: 'Duna',
        categoryId: books.id,
        collectionIds: ['ferias'],
        image: const ImageRef(source: ImageSource.gallery, fileName: 'a.jpg'),
      ),
    );
    await Hive.close();

    await openApp();
    expect(CategoryRepository().getAll().single.name, 'Livros');
    final item = ItemRepository().getAll().single;
    expect(item.categoryId, books.id);
    expect(item.collectionIds, ['ferias']);
    expect(item.image!.fileName, 'a.jpg');
  });
}
