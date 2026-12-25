import 'dart:async';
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
import 'package:trovero/features/share/models/link_preview.dart';
import 'package:trovero/features/share/models/shared_content.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../fake_cloud_repository.dart';
import '../../fake_link_preview_repository.dart';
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
    test('lugar do Google Maps', () {
      expectParsed(
        'Bar do Zé\nRua A, 10\n$video',
        name: 'Bar do Zé',
        link: video,
        description: 'Rua A, 10',
      );
    });
    test('texto longo vira descrição', () {
      final long = 'palavra ' * 20;
      expectParsed(long, description: long.trim());
    });
  });

  group('Lê a página do link', () {
    LinkPreview parse(String title, String link, {String site = ''}) =>
        LinkPreview.parse(
          '<meta content="$title" property="og:title"/>'
          "<meta property='og:site_name' content='$site'>"
          '<meta property="og:image" content="/foto.jpg?a=1&amp;b=2">',
          link: link,
        );

    test('tira o que o site põe em volta do nome', () {
      for (final (title, link, name) in [
        ('Bolo - TudoGostoso', 'https://www.tudogostoso.com.br/1', 'Bolo'),
        (
          'Confira Stranger Things | Site oficial da Netflix',
          'https://www.netflix.com/title/1',
          'Stranger Things',
        ),
        (
          'Ouça Duna – Álbum de Hans Zimmer | Spotify',
          'https://open.spotify.com/album/1',
          'Duna',
        ),
        (
          'Economize 40% em Stardew Valley no Steam',
          'https://store.steampowered.com/app/1',
          'Stardew Valley',
        ),
        ('Duna - Parte 2', 'https://exemplo.com', 'Duna - Parte 2'),
        ('Tom &amp; Jerry &#39;75', 'https://exemplo.com', "Tom & Jerry '75"),
      ]) {
        expect(parse(title, link).title, name);
      }
      expect(
        parse('Bolo', 'https://exemplo.com/x').imageUrl,
        'https://exemplo.com/foto.jpg?a=1&b=2',
      );
    });
    test('só vale se falar da mesma coisa que o nome recebido', () {
      const page = LinkPreview(title: 'Pizzaria São João');
      expect(page.matches('Pizzaria Sao Joao - Centro'), isTrue);
      expect(page.matches(''), isTrue);
      expect(page.matches('Entrar ou cadastrar-se'), isFalse);
    });
    test('ignora páginas genéricas', () {
      for (final title in ['Google Search', 'Pesquisa Google']) {
        expect(parse(title, 'https://www.google.com/search?q=a').title, isNull);
      }
      final generic = parse(
        'Google Maps',
        'https://www.google.com/maps',
        site: 'Google Maps',
      );
      expect(generic.title, isNull);
      expect(generic.imageUrl, isNull);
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

    testWidgets('uma imagem vira a foto do item, sem o nome do arquivo', (
      tester,
    ) async {
      await CategoryRepository().save(
        Category.create(
          name: 'Lugares',
          iconKey: 'travel',
          colorKey: 'blue',
          statusNames: null,
        ),
      );
      final image = File('${folder.path}/recebida.jpg')
        ..writeAsStringSync('foto');
      waiting = {
        'text': 'IMG_2031.jpg',
        'title': 'IMG_2031.jpg',
        'image': image.path,
      };
      await tester.pumpWidget(signedInApp());
      await tester.pumpAndSettle();
      expect(find.byTooltip('Mudar foto'), findsOneWidget);
      expect(find.text('IMG_2031.jpg'), findsNothing);

      await tester.enterText(find.byType(TextFormField).first, 'Praia');
      await tester.tap(find.text('Salvar item'));
      await tester.pumpAndSettle();
      final saved = ItemRepository().getAll().single;
      expect(saved.photo!.file.readAsStringSync(), 'foto');
      expect(image.existsSync(), isFalse);
    });

    testWidgets('completa o nome e a foto, sem apagar o que foi digitado', (
      tester,
    ) async {
      Future<void> open(Completer<void> answer) async {
        waiting = {'text': 'https://exemplo.com', 'title': 'Veja: Duna!!'};
        final image = File('${folder.path}/pagina.jpg')
          ..writeAsStringSync('foto');
        await tester.pumpWidget(
          signedInApp(
            null,
            null,
            null,
            FakeLinkPreviewRepository(
              preview: const LinkPreview(title: 'Duna', imageUrl: 'x'),
              image: image,
              beforeAnswer: () => answer.future,
            ),
          ),
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.text('Buscando título e foto...'), findsOneWidget);
      }

      final first = Completer<void>();
      await open(first);
      first.complete();
      await tester.pumpAndSettle();
      expect(find.text('Buscando título e foto...'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Duna'), findsOneWidget);
      expect(find.byTooltip('Mudar foto'), findsOneWidget);

      final second = Completer<void>();
      await open(second);
      await tester.enterText(find.byType(TextFormField).first, 'Meu nome');
      second.complete();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'Meu nome'), findsOneWidget);
    });

    testWidgets('mantém o nome recebido se a página for outra coisa', (
      tester,
    ) async {
      waiting = {'text': 'https://share.google/abc', 'title': 'Pizzaria do Zé'};
      await tester.pumpWidget(
        signedInApp(
          null,
          null,
          null,
          FakeLinkPreviewRepository(
            preview: const LinkPreview(title: 'Google Search', imageUrl: 'x'),
            image: File('${folder.path}/logo.jpg')..writeAsStringSync('logo'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(TextFormField, 'Pizzaria do Zé'),
        findsOneWidget,
      );
      expect(find.byTooltip('Usar foto'), findsOneWidget);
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
