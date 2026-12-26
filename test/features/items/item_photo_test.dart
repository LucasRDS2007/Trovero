import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

import '../../open_item.dart';
import '../../signed_in_app.dart';

void main() {
  /// PNG de 1 pixel.
  final pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwAD'
    'hgGAWjR9awAAAABJRU5ErkJggg==',
  );
  late Directory temp;
  late Directory folder;

  /// O que a galeria devolve; `null` é a pessoa desistir.
  File? picked;

  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    temp = Directory.systemTemp.createTempSync('trovero_photo');
    folder = Directory('${temp.path}/images');
    await ImageStorage.instance.load(folder: folder);
    picked = File('${temp.path}/galeria.png')..writeAsBytesSync(pixel);

    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/image_picker'),
          (call) async => picked?.path,
        );
    TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.trovero.app/photos'),
          (call) async => call.arguments,
        );
  });
  tearDown(() async {
    await Hive.close();
    temp.deleteSync(recursive: true);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Espera a foto escolhida abrir na tela de ajuste e confirma.
  Future<void> confirmCrop(WidgetTester tester) async {
    for (var i = 0; i < 50 && find.text('Usar foto').evaluate().isEmpty; i++) {
      // A leitura do arquivo só anda no tempo real.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pumpAndSettle();
    }
    await tap(tester, find.text('Usar foto'));
  }

  Future<Category> openCategory(
    WidgetTester tester, {
    List<String> itemsWithPhoto = const [],
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final books = Category.create(
      name: 'Livros',
      iconKey: 'book',
      colorKey: 'blue',
    );
    await CategoryRepository().save(books);
    for (final name in itemsWithPhoto) {
      await ItemRepository().save(
        Item.create(
          name: name,
          categoryId: books.id,
          description: 'Uma descrição longa. ' * 8,
          image: ImageStorage.instance.saveFromGallery((
            file: picked!,
            crop: null,
          )),
        ),
      );
    }
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
    await tap(tester, find.text('Livros'));
    return books;
  }

  testWidgets('Cria um item com foto, só guardando ao salvar', (tester) async {
    await openCategory(tester);
    await tap(tester, find.text('Novo item'));
    await tap(tester, find.byTooltip('Usar foto'));
    await confirmCrop(tester);
    expect(find.byType(AppPhoto), findsOneWidget);
    expect(folder.listSync(), isEmpty);

    await tester.enterText(find.byType(EditableText).first, 'Duna');
    await tap(tester, find.text('Salvar item'));
    expect(find.byType(AppPhoto), findsOneWidget);
    final saved = ItemRepository().getAll().single;
    expect(saved.photo!.file.existsSync(), isTrue);
    expect(folder.listSync(), hasLength(1));
  });

  testWidgets('Ajusta de novo sem perder a foto inteira', (tester) async {
    await openCategory(tester, itemsWithPhoto: ['Duna']);
    await tap(tester, find.text('Duna'));
    await openMenu(tester);
    await tap(tester, find.text('Mudar foto'));
    await tap(tester, find.text('Ajustar foto'));
    for (var i = 0; i < 50 && find.byType(Slider).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pumpAndSettle();
    }

    // Aproxima pelo controle e arrasta para a direita e para baixo.
    await tester.drag(find.byType(Slider), const Offset(400, 0));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(AppPhoto).first, const Offset(3000, 3000));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Usar foto'));

    final saved = ItemRepository().getAll().single.photo!;
    expect(saved.crop!.width, closeTo(.25, .001));
    expect(saved.crop!.left, closeTo(0, .001));
    expect(saved.crop!.top, closeTo(0, .001));
    expect(saved.file.readAsBytesSync(), pixel);
    expect(folder.listSync(), hasLength(1));
  });

  testWidgets('Arquivo que não é imagem mostra um aviso', (tester) async {
    await openCategory(tester);
    picked = File('${temp.path}/x.jpg')..writeAsStringSync('nada');
    await tap(tester, find.text('Novo item'));
    await tester.tap(find.byTooltip('Usar foto'));
    final message = find.text('Não foi possível abrir essa foto.');
    for (var i = 0; i < 50 && message.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(message, findsOneWidget);
    expect(find.byType(AppPhoto), findsNothing);
  });

  testWidgets('Desistir da galeria não muda nada', (tester) async {
    await openCategory(tester);
    picked = null;
    await tap(tester, find.text('Novo item'));
    await tap(tester, find.byTooltip('Usar foto'));
    expect(find.byType(AppPhoto), findsNothing);
  });

  testWidgets('Troca e remove nos detalhes, apagando a foto antiga', (
    tester,
  ) async {
    await openCategory(tester, itemsWithPhoto: ['Duna']);
    final original = ItemRepository().getAll().single.photo!.file;
    await tap(tester, find.text('Duna'));

    await openMenu(tester);
    await tap(tester, find.text('Mudar foto'));
    await tap(tester, find.text('Trocar foto'));
    await confirmCrop(tester);
    final replaced = ItemRepository().getAll().single.photo!.file;
    expect(replaced.path, isNot(original.path));
    expect(original.existsSync(), isFalse);
    expect(replaced.existsSync(), isTrue);

    // Mudar outra coisa não mexe na foto.
    await tap(tester, find.text('Curtindo'));
    expect(replaced.existsSync(), isTrue);

    await openMenu(tester);
    await tap(tester, find.text('Mudar foto'));
    await tap(tester, find.text('Remover foto'));
    expect(ItemRepository().getAll().single.image, isNull);
    expect(folder.listSync(), isEmpty);
    await openMenu(tester);
    expect(find.text('Usar foto'), findsOneWidget);
  });

  testWidgets('Desfazer a exclusão traz a foto de volta', (tester) async {
    await openCategory(tester, itemsWithPhoto: ['Duna']);
    final photo = ItemRepository().getAll().single.photo!.file;
    final bytes = photo.readAsBytesSync();
    await tap(tester, find.text('Duna'));
    await openMenu(tester);
    await tap(tester, find.text('Excluir item'));
    expect(photo.existsSync(), isFalse);

    await tap(tester, find.text('Desfazer'));
    expect(ItemRepository().getAll().single.photo!.file.path, photo.path);
    expect(photo.readAsBytesSync(), bytes);
  });

  testWidgets('Fechar a edição mantém a foto que estava salva', (tester) async {
    await openCategory(tester, itemsWithPhoto: ['Duna']);
    await tap(tester, find.text('Duna'));
    await openMenu(tester);
    await tap(tester, find.text('Editar item'));
    await tap(tester, find.byTooltip('Mudar foto'));
    await tap(tester, find.text('Remover foto'));
    await tap(tester, find.byTooltip('Fechar'));
    expect(ItemRepository().getAll().single.photo!.file.existsSync(), isTrue);
  });

  testWidgets('Excluir a categoria apaga as fotos dos itens', (tester) async {
    await openCategory(tester, itemsWithPhoto: ['Duna', 'Kindred']);
    expect(folder.listSync(), hasLength(2));
    await openMenu(tester);
    await tap(tester, find.text('Excluir categoria'));
    await tap(tester, find.text('Excluir categoria e itens'));
    expect(folder.listSync(), isEmpty);
  });

  // Um estouro de layout faz o teste falhar sozinho.
  for (final (size, scale) in [
    (const Size(320, 568), 2.0),
    (const Size(1024, 1366), 1.0),
  ]) {
    testWidgets('Telas com foto cabem em $size com fonte ${scale}x', (
      tester,
    ) async {
      const name = 'Um item com nome realmente muito comprido';
      await openCategory(
        tester,
        itemsWithPhoto: ['$name 1', '$name 2'],
        size: size,
        textScale: scale,
      );
      await tap(tester, find.text('$name 1'));
      expect(find.byType(ItemPage), findsOneWidget);
      await openMenu(tester);
      await tap(tester, find.text('Mudar foto'));
      await tap(tester, find.text('Trocar foto'));
      await confirmCrop(tester);
      await openMenu(tester);
      await tap(tester, find.text('Editar item'));
      expect(find.text('Editar item'), findsOneWidget);
    });
  }
}
