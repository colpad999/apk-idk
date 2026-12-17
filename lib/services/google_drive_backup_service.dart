import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'backup_service.dart';

/// Translate common Play Services failures without exposing provider details.
String googleSignInErrorMessage(PlatformException error) {
  final detail = '${error.code} ${error.message ?? ''}'.toLowerCase();
  if (detail.contains('api_exception: 10') || detail.contains('apiexception: 10') ||
      detail.contains('developer_error') || detail.contains('developer error')) {
    return 'Konfigurasi Google belum cocok. Package dan SHA-1 sertifikat APK harus didaftarkan di Google Cloud.';
  }
  if (detail.contains('network_error') || detail.contains('network error') || detail.contains('apiexception: 7')) {
    return 'Tidak dapat terhubung ke Google. Periksa internet dan coba lagi.';
  }
  if (detail.contains('sign_in_canceled') || detail.contains('sign_in_cancelled') || detail.contains('apiexception: 12501')) {
    return 'Login Google dibatalkan.';
  }
  return 'Login Google belum berhasil. Periksa Google Play Services, izin akun, koneksi, dan konfigurasi OAuth.';
}

const driveFileScope = 'https://www.googleapis.com/auth/drive.file';

/// Foreground-only, append-only snapshots. Never overwrites or deletes cloud data.
class GoogleDriveBackupService extends ChangeNotifier {
  GoogleDriveBackupService({required this.backup, GoogleSignIn? signIn, http.Client? client})
      : _signIn = signIn ?? GoogleSignIn(scopes: const [driveFileScope]),
        _client = client ?? http.Client();

  final BackupService backup;
  final GoogleSignIn _signIn;
  final http.Client _client;
  GoogleSignInAccount? account;
  String status = 'Belum masuk Google.';
  bool busy = false;
  bool driveAuthorized = false;
  bool _disposed = false;
  bool _foreground = true;
  Timer? _timer;
  String? _lastDigest;

  void _update() { if (!_disposed) notifyListeners(); }

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      account = await _signIn.signInSilently();
      if (account != null) {
        driveAuthorized = true;
        status = 'Terhubung. Backup otomatis saat aplikasi terbuka.';
        _start();
      }
    } catch (_) {
      status = 'Masuk ulang Google untuk mengaktifkan backup.';
    }
    _update();
  }

  Future<void> signIn() async {
    if (busy) return;
    busy = true; _update();
    try {
      final selected = await _signIn.signIn();
      if (selected == null) { status = 'Login Google dibatalkan.'; return; }
      account = selected;
      _lastDigest = null;
      driveAuthorized = false;
      status = 'Meminta izin Google Drive…';
      _update();
      driveAuthorized = await _signIn.requestScopes(const [driveFileScope]);
      if (!driveAuthorized) {
        status = 'Izin Drive belum diberikan. Backup otomatis belum aktif.';
        return;
      }
      status = 'Terhubung. Backup otomatis saat aplikasi terbuka.';
      _start();
    } on PlatformException catch (error) {
      status = googleSignInErrorMessage(error);
    } catch (_) {
      status = 'Login Google belum berhasil. Periksa koneksi dan coba lagi.';
    } finally { busy = false; _update(); }
    if (account != null && driveAuthorized) unawaited(upload());
  }

  /// Ask again only after a user gesture if access was declined earlier.
  Future<void> requestDriveAccess() async {
    if (busy || account == null) return;
    busy = true;
    status = 'Meminta izin Google Drive…';
    _update();
    try {
      driveAuthorized = await _signIn.requestScopes(const [driveFileScope]);
      status = driveAuthorized
          ? 'Terhubung. Backup otomatis saat aplikasi terbuka.'
          : 'Izin Drive belum diberikan. Backup otomatis belum aktif.';
      if (driveAuthorized) _start();
    } on PlatformException catch (error) {
      status = googleSignInErrorMessage(error);
    } catch (_) {
      status = 'Izin Drive belum dapat diminta. Coba lagi.';
    } finally { busy = false; _update(); }
    if (driveAuthorized) unawaited(upload());
  }

  void setForeground(bool foreground) {
    _foreground = foreground;
    if (!foreground) { _timer?.cancel(); }
    else if (account != null && driveAuthorized) { _start(); unawaited(upload()); }
  }

  void _start() {
    _timer?.cancel();
    if (!_foreground) return;
    _timer = Timer.periodic(const Duration(minutes: 5), (_) => unawaited(upload()));
  }

  Future<void> signOut() async {
    if (busy) return;
    _timer?.cancel();
    try { await _signIn.signOut(); } catch (_) { status = 'Tidak dapat keluar dari Google. Coba lagi.'; _start(); _update(); return; }
    account = null; _lastDigest = null; driveAuthorized = false;
    status = 'Keluar dari Google. Backup Drive tidak lagi berjalan.';
    _update();
  }

  Future<void> upload() async {
    final current = account;
    if (current == null || !driveAuthorized || busy || _disposed || !_foreground) { return; }
    busy = true; status = 'Menyiapkan backup…'; _update();
    try {
      final export = await backup.export();
      if (export.missingPhotoPaths.isNotEmpty) {
        status = 'Backup otomatis ditunda: ada foto yang tidak tersedia. Periksa backup manual.';
        return;
      }
      // Ignore the export timestamp so an unchanged snapshot is not uploaded repeatedly.
      final content = jsonDecode(utf8.decode(export.bytes)) as Map<String, dynamic>;
      content.remove('exported_at');
      final digest = sha256.convert(utf8.encode(jsonEncode(content))).toString();
      if (digest == _lastDigest) { status = 'Tidak ada perubahan sejak backup terakhir.'; return; }
      final headers = await current.authHeaders;
      final boundary = 'colpad_${DateTime.now().microsecondsSinceEpoch}';
      final metadata = jsonEncode({
        'name': 'colpad-backup-${DateTime.now().toUtc().toIso8601String().replaceAll(':', '-')}.json',
        'mimeType': 'application/json',
      });
      final prefix = utf8.encode('--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n$metadata\r\n--$boundary\r\nContent-Type: application/json\r\n\r\n');
      final suffix = utf8.encode('\r\n--$boundary--\r\n');
      final body = BytesBuilder(copy: false)..add(prefix)..add(export.bytes)..add(suffix);
      final response = await _client.post(
        Uri.https('www.googleapis.com', '/upload/drive/v3/files', {'uploadType': 'multipart', 'fields': 'id'}),
        headers: {...headers, 'Content-Type': 'multipart/related; boundary=$boundary'},
        body: body.takeBytes(),
      ).timeout(const Duration(minutes: 2));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        status = switch (response.statusCode) {
          401 => 'Sesi Google tidak berlaku. Keluar lalu masuk kembali dan periksa izin Drive.',
          403 => 'Google menolak akses Drive. Periksa izin akun, Drive API, dan konfigurasi OAuth.',
          429 => 'Google Drive sedang membatasi permintaan. Coba lagi nanti.',
          >= 500 => 'Google Drive sedang mengalami gangguan. Coba lagi nanti.',
          _ => 'Backup gagal dikirim ke Drive. Coba lagi atau gunakan backup manual.',
        };
        return;
      }
      final result = jsonDecode(response.body);
      if (result is! Map || result['id'] is! String || (result['id'] as String).isEmpty) {
        status = 'Google Drive belum mengonfirmasi file backup. Coba lagi dan periksa Drive.';
        return;
      }
      _lastDigest = digest;
      status = 'Backup tersimpan di Google Drive (My Drive).';
    } catch (_) {
      status = 'Backup gagal. Periksa koneksi dan coba lagi saat aplikasi terbuka.';
    } finally { busy = false; _update(); }
  }

  @override
  void dispose() { _disposed = true; _timer?.cancel(); _client.close(); super.dispose(); }
}
