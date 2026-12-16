import 'dart:io';
import 'dart:typed_data';

import 'package:apk_idk/services/drive_share_service.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('shares the exported bytes through the restricted cache location', () async {
    final dir = await Directory.systemTemp.createTemp('colpad_drive_test_');
    const channel = MethodChannel('colpad/test_drive_share');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? sharedPath;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'shareBackup');
      sharedPath = (call.arguments as Map)['path'] as String;
      return null;
    });
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await dir.delete(recursive: true);
    });
    await DriveShareService(cacheDirectory: () async => dir, channel: channel).share(Uint8List.fromList([1, 2, 3]));
    expect(sharedPath, startsWith('${dir.path}/drive_backup/'));
    expect(await File(sharedPath!).readAsBytes(), [1, 2, 3]);
  });
}
