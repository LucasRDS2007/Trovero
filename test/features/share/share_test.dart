import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/models/item_link.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/share/models/shared_content.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../fake_cloud_repository.dart';
import '../../signed_in_app.dart';

void main() {
  group('Separa o que chega', () {
    void expectParsed(
      String text, {
      String? title,
      String? name,
      String? link,
      String? description,
    }) {
      final shared = SharedContent.parse(text: text, title: title);
      expect(shared.name, name);
      expect(shared.link, link);
      expect(shared.description, description);
    }

    const video = 'https://youtu.be/abc?si=123';

    test('link com título à parte', () {
      expectParsed(
        'https://exemplo.com/duna',
        title: 'Duna - Livraria',
        name: 'Duna - Livraria',
        link: 'https://exemplo.com/duna',
      );
    });
    test('vídeo do YouTube', () {
      for (final title in [
        'Assista a "Duna: "Parte 2"" no YouTube',
        'Watch “Duna: "Parte 2"” on YouTube',
      ]) {
        expectParsed(video, title: title, name: 'Duna: "Parte 2"', link: video);
      }
    });
    test('só o link', () => expectParsed(video, link: video));
    test('título e link no mesmo texto', () {
      expectParsed(
        'Bolo de cenoura\n$video',
        name: 'Bolo de cenoura',
        link: video,
      );
    });
    test('trecho de uma página', () {
      expectParsed(
        '"Um trecho" $video',
        title: 'Resenha',
        name: 'Resenha',
        link: video,
        description: '"Um trecho"',
      );
    });
    test('texto longo vira descrição', () {
      final long = 'palavra ' * 20;
      expectParsed(long, description: long.trim());
    });
  });

  test('Aceita links como as pessoas escrevem', () {
    expect(ItemLink.parse(' youtube.com/abc '), 'https://youtube.com/abc');
    expect(ItemLink.parse('http://a.com'), 'http://a.com');
    for (final wrong in ['', 'duna', 'um link.com', 'javascript://a.com']) {
      expect(ItemLink.parse(wrong), isNull, reason: wrong);
    }
    expect(ItemLink.siteOf('https://www.youtube.com/watch'), 'youtube.com');
  });

  group('No app', () {
    const channel = MethodChannel('com.trovero.app/share');
    late Directory folder;
    Map<String, String?>? waiting;

    setUp(() async {
      folder = Directory.systemTemp.createTempSync('trovero_share');
      await LocalStorage.instance.load(inMemory: true);
      await ImageStorage.instance.load(folder: folder);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async {
            final shared = waiting;
            waiting = null;
            return shared;
          });
    });
    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      await Hive.close();
      folder.deleteSync(recursive: true);
    });

    testWidgets('abre um item preenchido, salva e envia o link', (
      tester,
    ) async {
      final cloud = FakeCloudRepository();
      await CategoryRepository().save(
        Category.create(
          name: 'Livros',
          iconKey: 'book',
          colorKey: 'blue',
          statusNames: null,
        ),
      );
      waiting = {'text': 'https://www.exemplo.com/duna', 'title': 'Duna'};
      await tester.pumpWidget(signedInApp(null, cloud));
      await tester.pumpAndSettle();
      expect(find.byType(ItemFormPage), findsOneWidget);
      await tester.tap(find.text('Salvar item'));
      await tester.pumpAndSettle();
      expect(find.byType(ItemFormPage), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final item = ItemRepository().getAll().single;
      expect(item.name, 'Duna');
      expect(item.link, 'https://www.exemplo.com/duna');
      expect(cloud.row('items', item.id)!['link'], item.link);

      await tester.tap(find.text('Livros'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Duna'));
      await tester.pumpAndSettle();
      expect(find.text('Abrir exemplo.com'), findsOneWidget);
    });

    testWidgets('com o app já aberto, também abre', (tester) async {
      await tester.pumpWidget(signedInApp());
      await tester.pumpAndSettle();
      expect(find.byType(ItemFormPage), findsNothing);

      waiting = {'text': 'https://exemplo.com', 'title': null};
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(const MethodCall('shared')),
        (_) {},
      );
      await tester.pumpAndSettle();
      expect(find.byType(ItemFormPage), findsOneWidget);
      expect(
        find.widgetWithText(TextFormField, 'https://exemplo.com'),
        findsOneWidget,
      );
    });
  });
}
