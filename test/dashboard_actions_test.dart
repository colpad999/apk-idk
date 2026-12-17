import 'package:apk_idk/app/colpad_app.dart';
import 'package:apk_idk/app/providers.dart';
import 'package:apk_idk/data/savings_database.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'support/fake_notification_gateway.dart';

void main() {
  setUpAll(() async => initializeDateFormatting('id_ID'));
  testWidgets('dashboard creation shortcuts open real editors', (tester) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(overrides: [
      savingsDatabaseProvider.overrideWith((ref) {
        final database = SavingsDatabase.forTesting(NativeDatabase.memory());
        ref.onDispose(database.close);
        return database;
      }),
      habitNotificationGatewayProvider.overrideWith((ref) => FakeHabitNotificationGateway()),
    ], child: const ColpadApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Tambah habit'), 250);
    await Scrollable.ensureVisible(tester.element(find.text('Tambah habit')), alignment: .35);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah habit'));
    await tester.pumpAndSettle();
    expect(find.text('TAMBAH HABIT'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Tambah tujuan'), 200);
    await Scrollable.ensureVisible(tester.element(find.text('Tambah tujuan')), alignment: .35);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah tujuan'));
    await tester.pumpAndSettle();
    expect(find.text('BUAT TARGET'), findsOneWidget);
  });
}
