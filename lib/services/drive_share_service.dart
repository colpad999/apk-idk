import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:path_provider/path_provider.dart';

/// Opens the Google Drive share target, not proof of an upload.
class DriveShareService {
  DriveShareService({Future<Directory> Function()? cacheDirectory, MethodChannel? channel})
      : _cacheDirectory = cacheDirectory ?? getTemporaryDirectory,
        _channel = channel ?? const MethodChannel('colpad/drive_share');

  final Future<Directory> Function() _cacheDirectory;
  final MethodChannel _channel;

  Future<void> share(Uint8List bytes) async {
    final cache = await _cacheDirectory();
    final folder = Directory('${cache.path}/drive_backup');
    await folder.create(recursive: true);
    // Do not delete current/in-flight shares; clean up only after seven days.
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    await for (final entry in folder.list(followLinks: false)) {
      if (entry is File) {
        try {
          if ((await entry.lastModified()).isBefore(cutoff)) { await entry.delete(); }
        } on FileSystemException {
          // Cache cleanup must not block backup.
        }
      }
    }
    final file = File('${folder.path}/colpad-backup-${DateTime.now().microsecondsSinceEpoch}.json');
    await file.writeAsBytes(bytes, flush: true);
    await _channel.invokeMethod<void>('shareBackup', {'path': file.path});
  }
}
