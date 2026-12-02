import 'package:apk_idk/app/theme/neo_theme.dart';
import 'package:apk_idk/shared/neo_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('window uses an unblurred black hard shadow and real action', (tester) async {
    var invoked = false;
    await tester.pumpWidget(MaterialApp(theme: NeoTheme.light(), home: Scaffold(
      body: NeoWindowCard(title: 'Ringkasan', action: IconButton(
        tooltip: 'Buka', onPressed: () => invoked = true, icon: const Icon(Icons.open_in_new),
      ), child: const Text('Data nyata')),
    )));
    final card = tester.widget<Container>(find.descendant(
      of: find.byType(NeoCard), matching: find.byWidgetPredicate((widget) => widget is Container && widget.decoration is BoxDecoration),
    ).first);
    final decoration = card.decoration! as BoxDecoration;
    expect(decoration.border!.top.color, const Color(0xFF000000));
    expect(decoration.border!.top.width, 2.5);
    expect(decoration.boxShadow!.single.blurRadius, 0);
    expect(decoration.boxShadow!.single.spreadRadius, 0);
    expect(decoration.boxShadow!.single.offset, const Offset(4, 4));
    await tester.tap(find.byTooltip('Buka'));
    expect(invoked, isTrue);
  });
}
