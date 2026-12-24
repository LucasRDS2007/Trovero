import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/categories/views/category_page.dart';
import 'package:trovero/features/home/views/widgets/home_tab_motion.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../signed_in_app.dart';

void main() {
  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    await CategoryRepository().save(
      Category.create(name: 'Livros', iconKey: 'book', colorKey: 'blue'),
    );
  });
  tearDown(Hive.close);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
  }

  double position(WidgetTester tester) =>
      HomeTabMotion.of(tester.element(find.byType(Navigator).first)).value;

  testWidgets('Fica parada enquanto outra tela abre e fecha', (tester) async {
    await open(tester);
    final profile = find.text('Perfil').last;
    final place = tester.getRect(profile);

    Future<void> expectStill() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.getRect(profile), place);
      }
      await tester.pumpAndSettle();
      expect(tester.getRect(profile), place);
    }

    await tester.tap(find.text('Livros'));
    await tester.pump();
    await expectStill();
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pump();
    await expectStill();
  });

  testWidgets('De dentro de uma categoria, volta e desliza até a área', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Livros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(position(tester), allOf(greaterThan(0), lessThan(2)));
    await tester.pumpAndSettle();
    expect(position(tester), 2);
    expect(find.byType(CategoryPage), findsNothing);
    expect(find.text('Sair da conta'), findsOneWidget);
  });

  testWidgets('Sem animações, troca direto', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pump();
    await tester.pump();
    expect(position(tester), 2);
  });

  testWidgets('Deslizar o dedo não troca de área', (tester) async {
    await open(tester);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    expect(position(tester), 0);
    expect(find.text('Livros').hitTestable(), findsOne);
  });

  testWidgets('Tocar em outra área no meio do caminho leva até ela', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.text('Categorias').last);
    await tester.pumpAndSettle();
    expect(position(tester), 0);
    expect(find.text('Livros').hitTestable(), findsOne);
  });
}
