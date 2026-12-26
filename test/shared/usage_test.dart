import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_review.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

import '../fake_usage_log.dart';
import '../signed_in_app.dart';

void main() {
  setUp(() => LocalStorage.instance.load(inMemory: true));
  tearDown(Hive.close);

  test('Nada do que a pessoa escreveu é registrado', () async {
    final usage = FakeUsageLog();
    final items = ItemsController(
      ItemRepository(),
      SettingsRepository(),
      usage: usage,
    );
    final item = Item.create(
      name: 'segredo',
      categoryId: 'categoria',
      description: 'segredo',
      notes: 'segredo',
      link: 'https://segredo.com',
    );
    await items.save(item);
    await items.setStatus(item, ItemStatus.done);
    await items.setReview(
      items.byId(item.id)!,
      const ItemReview(rating: 5, comment: 'segredo'),
    );
    await items.setProgress(items.byId(item.id)!, 'segredo');

    expect(usage.sent.map((event) => event.$1), [
      'item_created',
      'item_status_changed',
      'item_reviewed',
      'progress_saved',
    ]);
    expect(usage.sent.toString(), isNot(contains('segredo')));
    expect(
      () => usage.log(UsageEvent.itemCreated, {'name': 'segredo'}),
      throwsAssertionError,
    );
  });

  testWidgets('Pede permissão uma vez, e sair da conta apaga a resposta', (
    tester,
  ) async {
    final settings = SettingsRepository();
    await tester.pumpWidget(
      signedInApp(null, null, null, null, false, FakeUsageLog()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Não permitir'));
    await tester.pumpAndSettle();
    expect(settings.isUsageAllowed, isFalse);

    await tester.pumpWidget(
      signedInApp(null, null, null, null, false, FakeUsageLog()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Não permitir'), findsNothing);

    await settings.clearAccountSettings();
    expect(settings.isUsageAllowed, isNull);
  });
}
