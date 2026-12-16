import 'package:apk_idk/app/providers.dart';
import 'package:apk_idk/app/theme/neo_theme.dart';
import 'package:apk_idk/data/savings_database.dart';
import 'package:apk_idk/data/savings_transaction.dart';
import 'package:apk_idk/features/home/savings_home_page.dart';
import 'package:apk_idk/shared/neo_components.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'support/fake_notification_gateway.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x < y ? x : y) + .05);
}

void main() {
  setUpAll(() async => initializeDateFormatting('id_ID'));
  testWidgets('Home links and day badge stay readable across themes', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final variant in NeoThemeVariant.values) {
      int? openedTab;
      await tester.pumpWidget(ProviderScope(overrides: [
        savingsDatabaseProvider.overrideWith((ref) {
          final db = SavingsDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
        habitNotificationGatewayProvider.overrideWith((ref) => FakeHabitNotificationGateway()),
      ], child: MaterialApp(theme: NeoTheme.light(variant), home: Scaffold(body: DashboardPage(
        onAdd: ({type = TransactionType.income, goalId}) async {}, onOpenTab: (index) => openedTab = index,
      )))));
      await tester.pumpAndSettle();
      final link = find.text('Lihat semua').first;
      await tester.scrollUntilVisible(link, 250);
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      final button = tester.widget<TextButton>(find.ancestor(of: link, matching: find.byType(TextButton)).first);
      expect(contrast(button.style!.foregroundColor!.resolve({})!, button.style!.backgroundColor!.resolve({})!), greaterThanOrEqualTo(4.5), reason: variant.label);
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(openedTab, 5);
      await tester.scrollUntilVisible(find.text('Tambah habit'), 250);
      final actions = tester.widgetList<NeoActionButton>(find.byType(NeoActionButton)).toList();
      expect(actions.map((action) => action.color).toSet().length, 4, reason: variant.label);
      for (final action in actions) {
        expect(contrast(NeoPalette.forVariant(variant).text, action.color!), greaterThanOrEqualTo(4.5));
      }
      await tester.scrollUntilVisible(find.text('7 HARI'), 250);
      expect(find.text('7 HARI'), findsOneWidget);
      final p = NeoPalette.forVariant(variant);
      expect(contrast(p.text, p.accent), greaterThanOrEqualTo(4.5));
      expect(tester.takeException(), isNull, reason: variant.label);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
