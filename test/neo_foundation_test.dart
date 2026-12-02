import 'package:apk_idk/app/theme/neo_theme.dart';
import 'package:apk_idk/shared/neo_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('progress exposes a clamped value to accessibility services', (tester) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: NeoTheme.light(),
      home: const Scaffold(body: NeoProgressBar(progress: 1.5)),
    ));
    expect(tester.getSemantics(find.byType(NeoProgressBar)),
        matchesSemantics(label: 'Progres', value: '100 persen'));
  });

  testWidgets('shared states and search adapt to all four palettes', (tester) async {
    for (final variant in NeoThemeVariant.values) {
      String query = '';
      await tester.pumpWidget(MaterialApp(
        theme: NeoTheme.light(variant),
        home: Scaffold(body: ListView(children: [
          const NeoLoadingState(message: 'Memuat target…'),
          NeoSearchField(label: 'Cari fitur', onChanged: (value) => query = value),
        ])),
      ));
      expect(find.text('Memuat target…'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'habit');
      expect(query, 'habit');
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration?.labelText, 'Cari fitur');
      expect(tester.takeException(), isNull, reason: variant.label);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
