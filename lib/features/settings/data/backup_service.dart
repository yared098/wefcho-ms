import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/storage/app_storage_paths.dart';

/// Consistent SQLite snapshot backup & restore service.
class BackupService {
  BackupService(this._database, this._storagePaths);

  final AppDatabase _database;
  final AppStoragePaths _storagePaths;

  /// Creates a consistent SQLite snapshot using `VACUUM INTO` (with fallback copy).
  Future<String> createBackup({String? targetDirectory}) async {
    final String stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final String dir = targetDirectory ?? _storagePaths.backupsDir.path;
    final String targetPath = p.join(dir, 'wefcho_ms_backup_$stamp.db');
    final File targetFile = File(targetPath);
    if (await targetFile.exists()) {
      await targetFile.delete();
    }

    try {
      final String escaped = targetPath.replaceAll("'", "''");
      await _database.raw.execute("VACUUM INTO '$escaped'");
    } catch (_) {
      await File(_storagePaths.databaseFilePath).copy(targetPath);
    }

    await _database.raw.update(
      'business_settings',
      <String, Object?>{
        'last_backup_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = 1',
    );

    return targetPath;
  }

  /// Validates and restores a SQLite backup file.
  Future<void> restoreBackup(String sourceBackupPath) async {
    final File source = File(sourceBackupPath);
    if (!await source.exists()) {
      throw StateError('Backup file not found');
    }
    // Validate it is a valid SQLite header ("SQLite format 3\0")
    final List<int> header = await source.openRead(0, 16).first;
    final String magic = String.fromCharCodes(header.take(15));
    if (magic != 'SQLite format 3') {
      throw StateError('Selected file is not a valid SQLite backup');
    }
    await _database.close();
    await source.copy(_storagePaths.databaseFilePath);
  }
}
