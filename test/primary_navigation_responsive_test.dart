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
  testWidgets('primary tabs render and navigate at common screen sizes', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in [const Size(320, 700), const Size(360, 780), const Size(393, 852), const Size(430, 932), const Size(800, 1100)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(ProviderScope(overrides: [
        savingsDatabaseProvider.overrideWith((ref) {
          final db = SavingsDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
        habitNotificationGatewayProvider.overrideWith((ref) => FakeHabitNotificationGateway()),
      ], child: const ColpadApp()));
      await tester.pumpAndSettle();
      for (final tab in ['Habit', 'Savings', 'More', 'Home']) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$tab at $size');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
