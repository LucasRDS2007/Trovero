import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/sync/models/sync_repository.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/storage/account_storage.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/shared/widgets/app_loading_bands.dart';

import '../../fake_auth_repository.dart';
import '../../fake_cloud_repository.dart';
import '../../fake_network_monitor.dart';
import '../../signed_in_app.dart';

void main() {
  late Directory folder;
  late FakeCloudRepository cloud;
  late FakeAuthRepository auth;
  late CategoryRepository categories;
  late CollectionRepository collections;
  late ItemRepository items;
  late SyncRepository sync;

  /// Outro aparelho: tudo vazio, com a mesma nuvem.
  Future<void> openDevice() async {
    await Hive.close();
    await LocalStorage.instance.load(inMemory: true);
    ImageStorage.instance.deleteAll();
    categories = CategoryRepository();
    collections = CollectionRepository();
    items = ItemRepository();
    sync = SyncRepository(auth, cloud, categories, collections, items);
  }

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('trovero_sync');
    await ImageStorage.instance.load(folder: folder);
    cloud = FakeCloudRepository();
    auth = FakeAuthRepository(account: FakeAuthRepository.marina);
    await openDevice();
  });
  tearDown(() async {
    await Hive.close();
    folder.deleteSync(recursive: true);
  });

  Category books() => Category.create(
    name: 'Livros',
    iconKey: 'book',
    colorKey: 'blue',
    statusNames: ['Quero ler', 'Lendo', 'Lido'],
  );

  test(
    'O que foi criado antes da conta aparece inteiro em outro aparelho',
    () async {
      final category = books();
      final collection = ItemCollection.create(
        name: 'Férias',
        description: 'Sol',
      );
      final photo = File('${folder.path}/galeria')..writeAsStringSync('foto');
      final item = Item.create(
        name: 'Duna',
        categoryId: category.id,
        statusId: ItemStatus.enjoying.id,
        description: 'Frank Herbert',
        collectionIds: [collection.id],
        image: ImageStorage.instance.saveFromGallery((
          file: photo,
          crop: const PhotoCrop(
            left: 0,
            top: .25,
            width: 1,
            height: .5,
            imageRatio: 1.5,
          ),
        )),
      );
      await categories.save(category);
      await collections.save(collection);
      await items.save(item);
      expect(sync.pendingCount, 3);

      await sync.sync();
      expect(sync.pendingCount, 0);
      expect(cloud.row('items', item.id)!['category_id'], category.id);

      await openDevice();
      await sync.sync();
      await sync.downloadPhotos();
      expect(sync.pendingCount, 0);
      expect(categories.byId(category.id)!.statusNames, category.statusNames);
      expect(collections.byId(collection.id)!.description, 'Sol');
      final copy = items.byId(item.id)!;
      expect(copy.name, 'Duna');
      expect(copy.status, ItemStatus.enjoying);
      expect(copy.collectionIds, [collection.id]);
      expect(copy.photo!.file.readAsStringSync(), 'foto');
      expect(copy.photo!.crop!.top, .25);
    },
  );

  test('Excluir em um aparelho exclui no outro', () async {
    final category = books();
    await categories.save(category);
    await sync.sync();
    await categories.deleteAll([category]);
    await sync.sync();
    expect(cloud.row('categories', category.id)!['deleted_at'], isNotNull);

    await openDevice();
    await sync.sync();
    expect(categories.getAll(), isEmpty);
  });

  test('Desfazer uma exclusão já enviada volta nos outros aparelhos', () async {
    final item = Item.create(name: 'Duna', categoryId: books().id);
    await items.save(item);
    await sync.sync();
    await items.deleteAll([item]);
    await sync.sync();

    expect(await items.restore(item), isTrue);
    await sync.sync();
    await openDevice();
    // Em um aparelho sem o registro, como depois de sair, não há o que desfazer.
    expect(await items.restore(item), isFalse);
    await sync.sync();
    expect(items.getAll().single.name, 'Duna');
  });

  test('Se mudou nos dois lados, vale a alteração mais recente', () async {
    Category renamed(Category category, String name) => category.edited(
      name: name,
      iconKey: category.iconKey,
      colorKey: category.colorKey,
      statusNames: category.statusNames,
      tracksProgress: category.tracksProgress,
    );
    final category = books();
    await categories.save(category);
    await sync.sync();

    // O outro aparelho muda depois, mas envia antes.
    await categories.save(renamed(category, 'Mudou aqui primeiro'));
    final other = categories.byId(category.id)!;
    await cloud.push('categories', [
      {
        ...cloud.row('categories', category.id)!,
        'name': 'Mudou lá depois',
        'updated_at': other.sync.updatedAt
            .add(const Duration(minutes: 1))
            .toIso8601String(),
      },
    ]);
    await sync.sync();
    expect(categories.byId(category.id)!.name, 'Mudou lá depois');
    expect(sync.pendingCount, 0);

    // Uma mudança em cima dela vale, mesmo com o relógio daqui atrasado.
    await categories.save(renamed(categories.byId(category.id)!, 'Final'));
    await sync.sync();
    expect(cloud.row('categories', category.id)!['name'], 'Final');
  });

  test('O que muda durante o envio continua pendente', () async {
    final category = books();
    await categories.save(category);
    cloud.duringPush = () async {
      cloud.duringPush = null;
      await categories.save(categories.byId(category.id)!);
    };
    await sync.sync();
    expect(sync.pendingCount, 1);
    await sync.sync();
    expect(sync.pendingCount, 0);
  });

  test('Sem internet, nada se perde', () async {
    await categories.save(books());
    cloud.isOffline = true;
    await expectLater(sync.sync(), throwsA(isA<SocketException>()));
    expect(categories.getAll(), hasLength(1));
    expect(sync.pendingCount, 1);
  });

  test('Outra conta não vê nem recebe os dados da anterior', () async {
    final category = books();
    await categories.save(category);
    await sync.sync();

    auth.account = (id: 'joao', name: 'João', email: 'joao@email.com');
    cloud.userId = 'joao';
    await AccountStorage().claim('joao');
    expect(categories.getAll(), isEmpty);
    await sync.sync();
    expect(cloud.row('categories', category.id), isNull);

    // Quem volta recebe tudo de novo.
    auth.account = FakeAuthRepository.marina;
    cloud.userId = 'marina';
    await sync.sync();
    expect(categories.getAll(), hasLength(1));
  });

  test('Se a conta mudar durante a espera, para sem gravar', () async {
    await categories.save(books());
    cloud.duringPush = () async => auth.account = null;
    await expectLater(sync.sync(), throwsStateError);
    expect(sync.pendingCount, 1);
  });

  test('A limpeza apaga da nuvem só as fotos sem uso', () async {
    final photo = File('${folder.path}/galeria')..writeAsStringSync('foto');
    ImageRef copy() =>
        ImageStorage.instance.saveFromGallery((file: photo, crop: null));
    String pathOf(ImageRef image) => 'marina/${image.fileName}';

    final [replaced, current, cover] = [copy(), copy(), copy()];
    final item = Item.create(
      name: 'Duna',
      categoryId: 'livros',
      image: replaced,
    );
    await items.save(item);
    await collections.save(
      ItemCollection.create(name: 'Férias').withCover(cover),
    );
    await sync.sync();
    await items.save(item.withImage(current));
    await sync.sync();
    // De um registro que outro aparelho ainda está enviando.
    cloud.photos['marina/nova.jpg'] = Uint8List(1);
    cloud.recentPhotos.add('marina/nova.jpg');

    // Em outro aparelho, que nem tem os registros ainda.
    await openDevice();
    await sync.cleanPhotos();
    expect(cloud.photos.keys, {
      pathOf(current),
      pathOf(cover),
      'marina/nova.jpg',
    });

    // Só uma vez por semana.
    cloud.photos['marina/solta.jpg'] = Uint8List(1);
    await sync.cleanPhotos();
    expect(cloud.photos, contains('marina/solta.jpg'));
  });

  testWidgets('A lista aparece sem esperar as fotos', (tester) async {
    final photo = File('${folder.path}/galeria')..writeAsStringSync('foto');
    final collection = ItemCollection.create(name: 'Férias').withCover(
      ImageStorage.instance.saveFromGallery((file: photo, crop: null)),
    );
    await categories.save(books());
    await collections.save(collection);
    await sync.sync();
    await openDevice();

    final answer = Completer<void>();
    cloud.beforePhoto = () => answer.future;
    await tester.pumpWidget(signedInApp(auth, cloud));
    await tester.pumpAndSettle();
    expect(find.text('Livros'), findsOneWidget);
    final file = collections.byId(collection.id)!.photo!.file;
    expect(file.existsSync(), isFalse);

    answer.complete();
    await tester.pumpAndSettle();
    expect(file.existsSync(), isTrue);
  });

  testWidgets('Em um aparelho novo, espera tudo chegar antes de mostrar', (
    tester,
  ) async {
    await categories.save(books());
    await sync.sync();
    await openDevice();

    cloud.isOffline = true;
    await tester.pumpWidget(signedInApp(auth, cloud));
    await tester.pumpAndSettle();
    expect(find.text('Não deu para buscar suas coisas'), findsOneWidget);
    expect(find.text('Crie sua primeira categoria'), findsNothing);

    // Com a internet de volta, mas lenta.
    final answer = Completer<void>();
    cloud
      ..isOffline = false
      ..beforePull = () => answer.future;
    await tester.tap(find.text('Não deu para buscar suas coisas'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AppLoadingBands), findsOneWidget);

    answer.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AppLoadingBands), findsNothing);
    expect(find.text('Livros'), findsOneWidget);
  });

  group('Ao sair da conta', () {
    Future<void> openSignOut(WidgetTester tester) async {
      await tester.pumpWidget(signedInApp(auth, cloud));
      await tester.pumpAndSettle();
      final category = books();
      await categories.save(category);
      await SettingsRepository().saveItemOrder(category.id, 'name');
      await SettingsRepository().saveThemeMode(ThemeMode.dark);
      File('${folder.path}/foto.jpg').writeAsStringSync('foto');
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sair da conta'));
      await tester.pumpAndSettle();
    }

    testWidgets('envia o que falta e limpa o aparelho', (tester) async {
      await openSignOut(tester);
      final id = categories.getAll().single.id;
      expect(cloud.row('categories', id), isNotNull);

      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
      expect(categories.isEmpty, isTrue);
      expect(folder.listSync(), isEmpty);
      expect(LocalStorage.instance.settings.keys, ['themeMode']);

      // Ao entrar de novo, tudo volta.
      auth.account = FakeAuthRepository.marina;
      await sync.sync();
      expect(categories.byId(id)!.name, 'Livros');
    });

    testWidgets('sem internet, avisa que vai perder e deixa desistir', (
      tester,
    ) async {
      cloud.isOffline = true;
      await openSignOut(tester);
      expect(find.text('Sair mesmo assim'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(categories.getAll(), hasLength(1));
      expect(auth.account, isNotNull);
    });
  });

  testWidgets('Excluir a conta apaga tudo, ou nada se a nuvem falhar', (
    tester,
  ) async {
    await categories.save(books());
    await sync.sync();
    final id = categories.getAll().single.id;
    await tester.pumpWidget(signedInApp(auth, cloud));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    Future<void> delete() async {
      await tester.ensureVisible(find.text('Excluir conta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir conta'));
      await tester.pumpAndSettle();
      // O botão começa travado, para ninguém excluir por impulso.
      await tester.tap(find.textContaining('Espere'));
      await tester.pumpAndSettle();
      expect(find.text('Excluir a conta?'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.text('Excluir para sempre'));
      await tester.pumpAndSettle();
    }

    cloud.isOffline = true;
    await delete();
    expect(find.textContaining('Não foi possível excluir'), findsOneWidget);
    expect(auth.account, isNotNull);
    expect(categories.byId(id), isNotNull);
    // O aviso sai de cima do botão.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    cloud.isOffline = false;
    await delete();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(auth.account, isNull);
    expect(categories.isEmpty, isTrue);
    expect(cloud.row('categories', id), isNull);
  });

  testWidgets('Teclado preso não corta telas sem campos', (tester) async {
    final category = books();
    await categories.save(category);
    await items.save(
      Item.create(
        name: 'Duna',
        categoryId: category.id,
        statusId: ItemStatus.enjoying.id,
      ),
    );
    await tester.pumpWidget(signedInApp(auth, cloud));
    await tester.pumpAndSettle();
    addTearDown(tester.view.reset);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);

    final screen = tester.getSize(find.byType(MaterialApp)).height;
    void expectFullHeight() => expect(
      tester.getSize(find.byType(SingleChildScrollView).last).height,
      greaterThan(screen * .9),
    );
    await tester.tap(find.text('Livros'));
    await tester.pumpAndSettle();
    expectFullHeight();
    await tester.tap(find.text('Duna'));
    await tester.pumpAndSettle();
    expectFullHeight();
  });

  group('Avisos', () {
    const offline = 'Sem conexão. Reconecte para sincronizar.';
    const unreachable = 'A nuvem não respondeu. Vamos tentar de novo.';
    const saved = 'Salvo na nuvem';

    testWidgets('sem rede, a faixa fica até sincronizar', (tester) async {
      final network = FakeNetworkMonitor();
      await tester.pumpWidget(signedInApp(auth, cloud, network));
      await tester.pumpAndSettle();
      expect(find.text(saved), findsNothing);

      cloud.isOffline = true;
      network.change(isConnected: false);
      await tester.pumpAndSettle();
      expect(find.text(offline), findsOneWidget);
      await categories.save(books());
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(find.text(offline), findsOneWidget);

      cloud.isOffline = false;
      network.change(isConnected: true);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(offline), findsNothing);
      expect(find.text(saved), findsOneWidget);
      expect(sync.pendingCount, 0);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(saved), findsNothing);
    });

    testWidgets('abrir o app já sem rede também avisa', (tester) async {
      cloud.isOffline = true;
      final network = FakeNetworkMonitor()..change(isConnected: false);
      await tester.pumpWidget(signedInApp(auth, cloud, network));
      await tester.pumpAndSettle();
      expect(find.text(offline), findsOneWidget);
    });

    testWidgets('com rede, só avisa se falhar duas vezes', (tester) async {
      cloud.isOffline = true;
      await tester.pumpWidget(signedInApp(auth, cloud));
      await tester.pumpAndSettle();
      expect(find.text(unreachable), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(unreachable), findsOneWidget);
    });
  });

  testWidgets('Perfil avisa do que falta e tenta de novo sozinho', (
    tester,
  ) async {
    cloud.isOffline = true;
    await tester.pumpWidget(signedInApp(auth, cloud));
    await tester.pumpAndSettle();
    await categories.save(books());
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('1 alteração ainda não foi para a nuvem'), findsOneWidget);

    cloud.isOffline = false;
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Tudo salvo na nuvem'), findsOneWidget);
    expect(sync.pendingCount, 0);
  });
}
