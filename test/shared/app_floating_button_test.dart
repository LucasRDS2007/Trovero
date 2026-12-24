import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trovero/shared/theme/app_theme.dart';
import 'package:trovero/shared/widgets/app_facet_plate.dart';
import 'package:trovero/shared/widgets/app_floating_button.dart';
import 'package:trovero/shared/widgets/app_notice.dart';

void main() {
  late int taps;
  setUp(() => taps = 0);

  Future<void> show(WidgetTester tester, {double height = 3000}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppFloatingButton(
            label: 'Novo item',
            onPressed: () => taps++,
            child: ListView(children: [SizedBox(height: height)]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double width(WidgetTester tester) =>
      tester.getSize(find.byType(AppFacetPlate)).width;

  Future<void> drag(WidgetTester tester, double dy) async {
    await tester.drag(find.byType(ListView), Offset(0, dy));
    await tester.pumpAndSettle();
  }

  testWidgets('Encolhe ao descer, volta ao subir e sempre responde', (
    tester,
  ) async {
    await show(tester);
    final full = width(tester);

    await drag(tester, -400);
    expect(width(tester), 60);
    await tester.tap(find.byType(AppFacetPlate));
    expect(taps, 1);
    // O leitor de tela continua dizendo o nome.
    expect(find.bySemanticsLabel('Novo item'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Novo item')).rect.size,
      const Size(60, 56),
    );

    await drag(tester, 100);
    expect(width(tester), full);
  });

  testWidgets('Volta se a lista encolher até caber na tela', (tester) async {
    await show(tester);
    final full = width(tester);
    await drag(tester, -400);
    await show(tester, height: 100);
    expect(width(tester), full);
  });

  testWidgets('Um movimento pequeno não encolhe, e a troca é gradual', (
    tester,
  ) async {
    await show(tester);
    final full = width(tester);
    final list = tester.state<ScrollableState>(find.byType(Scrollable));
    list.position.jumpTo(20);
    await tester.pumpAndSettle();
    expect(width(tester), full);

    list.position.jumpTo(60);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(width(tester), inExclusiveRange(80, full - 20));
  });

  testWidgets('O aviso abre a partir do botão e se recolhe aos poucos', (
    tester,
  ) async {
    await show(tester);
    AppNotice.show(
      tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)),
      icon: Icons.delete,
      message: 'Excluído',
    );
    double notice() => tester
        .getSize(
          find.ancestor(
            of: find.text('Excluído'),
            matching: find.byType(AppFacetPlate),
          ),
        )
        .width;

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final opening = notice();
    await tester.pumpAndSettle();
    final open = notice();
    expect(opening, inExclusiveRange(100, open - 100));

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(notice(), inExclusiveRange(100, open - 100));
    await tester.pumpAndSettle();
    expect(find.text('Excluído'), findsNothing);
  });
}
