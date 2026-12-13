import 'package:apk_idk/features/backup/backup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Drive backup explains manual selection and cancellation is safe', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: BackupPage())));
    expect(find.text('Simpan ke Drive'), findsOneWidget);
    await tester.tap(find.text('Simpan ke Drive'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan backup ke Google Drive'), findsOneWidget);
    expect(find.textContaining('Colpad tidak memilih Drive secara otomatis'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan ke Drive'), findsOneWidget);
    await tester.ensureVisible(find.text('Pulihkan dari Drive'));
    await tester.tap(find.text('Pulihkan dari Drive'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tidak menggabungkan atau menimpa'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
