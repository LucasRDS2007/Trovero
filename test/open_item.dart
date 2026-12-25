import 'package:flutter_test/flutter_test.dart';
import 'package:trovero/features/items/views/widgets/item_taps.dart';

/// Abre um item da lista, esperando o tempo do segundo toque.
Future<void> openItem(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pump(ItemTaps.doubleTapWindow);
  await tester.pumpAndSettle();
}

/// Abre a lista do botão "⋯" do topo.
Future<void> openMenu(WidgetTester tester) async {
  final button = find.byTooltip('Mais opções');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}
