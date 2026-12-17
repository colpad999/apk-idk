import 'dart:convert';
import 'dart:typed_data';

import 'package:apk_idk/services/backup_service.dart';
import 'package:apk_idk/services/google_drive_backup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Account extends Fake implements GoogleSignInAccount {
  @override
  Future<Map<String, String>> get authHeaders async => {'Authorization': 'Bearer test-token'};
}
class _SignIn extends Fake implements GoogleSignIn {
  final _Account account = _Account();
  @override
  Future<GoogleSignInAccount?> signInSilently({bool suppressErrors = true, bool reAuthenticate = false}) async => account;
}
class _InteractiveSignIn extends Fake implements GoogleSignIn {
  final _Account account = _Account();
  bool granted = false;
  int requests = 0;
  @override
  Future<GoogleSignInAccount?> signIn() async => account;
  @override
  Future<bool> requestScopes(List<String> scopes) async {
    requests++;
    expect(scopes, [driveFileScope]);
    return granted;
  }
}
class _Backup extends Fake implements BackupService {
  bool missing = false;
  @override
  Future<BackupExport> export() async => BackupExport(
    bytes: Uint8List.fromList(utf8.encode('{"exported_at":"now","data":{"x":1}}')),
    missingPhotoPaths: missing ? ['foto'] : [],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Google configuration and network errors give safe guidance', () {
    expect(googleSignInErrorMessage(PlatformException(code: 'sign_in_failed', message: 'com.google.android.gms.common.api.ApiException: 10:')), contains('SHA-1'));
    expect(googleSignInErrorMessage(PlatformException(code: 'network_error')), contains('internet'));
    expect(googleSignInErrorMessage(PlatformException(code: 'sign_in_canceled')), contains('dibatalkan'));
  });
  test('Drive permission is requested after login; denial prevents upload', () async {
    final signIn = _InteractiveSignIn();
    var uploads = 0;
    final service = GoogleDriveBackupService(backup: _Backup(), signIn: signIn, client: MockClient((_) async {
      uploads++;
      return http.Response('{}', 200);
    }));
    addTearDown(service.dispose);
    await service.signIn();
    expect(signIn.requests, 1);
    expect(service.account, isNotNull);
    expect(service.driveAuthorized, isFalse);
    await service.upload();
    expect(uploads, 0);
    expect(service.status, contains('belum diberikan'));
  });
  test('uploads append-only snapshot once per unchanged session and pauses offline work', () async {
    final backup = _Backup();
    var uploads = 0;
    final client = MockClient((request) async {
      uploads++;
      expect(request.url.host, 'www.googleapis.com');
      expect(request.url.path, '/upload/drive/v3/files');
      expect(request.method, 'POST');
      expect(request.headers['authorization'], 'Bearer test-token');
      return http.Response('{"id":"one"}', 200);
    });
    final service = GoogleDriveBackupService(backup: backup, signIn: _SignIn(), client: client);
    addTearDown(service.dispose);
    await service.initialize();
    await service.upload();
    expect(uploads, 1);
    await service.upload();
    expect(uploads, 1);
    service.setForeground(false);
    await service.upload();
    expect(uploads, 1);
  });
  test('a rejected or unconfirmed upload never reports success', () async {
    var code = 403;
    final service = GoogleDriveBackupService(backup: _Backup(), signIn: _SignIn(), client: MockClient((_) async {
      return http.Response('{}', code);
    }));
    addTearDown(service.dispose);
    await service.initialize();
    await service.upload();
    expect(service.status, contains('menolak'));
    code = 200;
    await service.upload();
    expect(service.status, contains('belum mengonfirmasi'));
  });
  test('missing photos stop upload instead of creating an incomplete snapshot', () async {
    final backup = _Backup()..missing = true;
    var uploads = 0;
    final service = GoogleDriveBackupService(backup: backup, signIn: _SignIn(), client: MockClient((_) async {
      uploads++;
      return http.Response('{}', 200);
    }));
    addTearDown(service.dispose);
    await service.initialize();
    await service.upload();
    expect(uploads, 0);
    expect(service.status, contains('foto'));
  });
}
