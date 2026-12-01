import 'package:apk_idk/app/colpad_app.dart';
import 'package:apk_idk/app/providers.dart';
import 'package:apk_idk/data/habit_repository.dart';
import 'package:apk_idk/data/savings_database.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'support/fake_notification_gateway.dart';

void main() {
  setUpAll(() async => initializeDateFormatting('id_ID'));
  testWidgets('dashboard checklist records actual habit completion', (tester) async {
    final db = SavingsDatabase.forTesting(NativeDatabase.memory());
    final repo = HabitRepository(db);
    final id = await repo.save(name: 'Minum air', startDate: DateTime.now());
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(overrides: [
      savingsDatabaseProvider.overrideWithValue(db),
      habitNotificationGatewayProvider.overrideWith((ref) => FakeHabitNotificationGateway()),
    ], child: const ColpadApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byTooltip('Tandai selesai Minum air'), 250);
    await Scrollable.ensureVisible(tester.element(find.byTooltip('Tandai selesai Minum air')), alignment: .4);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tandai selesai Minum air'));
    await tester.pumpAndSettle();
    expect((await repo.get(id))!.isComplete(DateTime.now()), isTrue);
    expect(find.byTooltip('Batalkan selesai Minum air'), findsOneWidget);
  });
}
