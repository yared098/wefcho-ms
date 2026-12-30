import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';

/// Manages local application data directories for Wefcho-MS.
///
/// Never relies on temporary folders or the current working directory.
class AppStoragePaths {
  AppStoragePaths._(this.rootDir);

  Directory rootDir;

  Directory get databaseDir => Directory(p.join(rootDir.path, 'database'));
  Directory get productImagesDir =>
      Directory(p.join(rootDir.path, 'images', 'products'));
  Directory get workerImagesDir =>
      Directory(p.join(rootDir.path, 'images', 'workers'));
  Directory get exportsDir => Directory(p.join(rootDir.path, 'exports'));
  Directory get backupsDir => Directory(p.join(rootDir.path, 'backups'));

  String get databaseFilePath => p.join(databaseDir.path, 'wefcho_ms.db');

  static Future<AppStoragePaths> initialize() async {
    final Directory appSupportDir = await getApplicationSupportDirectory();
    final File locationFile = File(
      p.join(appSupportDir.path, 'wefcho_ms_storage_path.txt'),
    );
    Directory root = Directory(p.join(appSupportDir.path, 'wefcho_ms'));
    if (await locationFile.exists()) {
      final String selectedPath = (await locationFile.readAsString()).trim();
      // Android's directory picker returns a SAF content URI, not a path that
      // SQLite and dart:io can open. Keep live app data in its private folder.
      if (selectedPath.isNotEmpty &&
          !(Platform.isAndroid && selectedPath.startsWith('content://'))) {
        root = Directory(selectedPath);
      }
    }
    try {
      return await forDirectory(root);
    } on FileSystemException {
      if (!Platform.isAndroid ||
          root.path == p.join(appSupportDir.path, 'wefcho_ms')) {
        rethrow;
      }
      return forDirectory(Directory(p.join(appSupportDir.path, 'wefcho_ms')));
    }
  }

  /// Copies all live app files into `<parent>/Wefcho-MS` and switches the
  /// shared database manager to the copied database.
  Future<void> moveToParentDirectory(
    String parentPath, {
    required AppDatabase database,
  }) async {
    final String normalizedSource = p.normalize(p.absolute(rootDir.path));
    final Directory target = Directory(p.join(parentPath, 'Wefcho-MS'));
    final String normalizedTarget = p.normalize(p.absolute(target.path));
    if (normalizedSource == normalizedTarget) return;
    if (normalizedTarget.startsWith('$normalizedSource${p.separator}')) {
      throw ArgumentError('Choose a folder outside the current app folder.');
    }

    await target.create(recursive: true);
    await database.raw.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    await for (final FileSystemEntity entity in rootDir.list(
      recursive: true,
      followLinks: false,
    )) {
      final String relativePath = p.relative(entity.path, from: rootDir.path);
      final String destinationPath = p.join(target.path, relativePath);
      if (entity is Directory) {
        await Directory(destinationPath).create(recursive: true);
      } else if (entity is File) {
        final File destination = File(destinationPath);
        await destination.parent.create(recursive: true);
        await entity.copy(destination.path);
      }
    }

    final Directory appSupportDir = await getApplicationSupportDirectory();
    final File locationFile = File(
      p.join(appSupportDir.path, 'wefcho_ms_storage_path.txt'),
    );
    final String previousPath = rootDir.path;
    await locationFile.writeAsString(target.path);
    try {
      await database.switchTo(p.join(target.path, 'database', 'wefcho_ms.db'));
      rootDir = target;
      await database.raw.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    } catch (_) {
      await locationFile.writeAsString(previousPath);
      rethrow;
    }
  }

  static Future<AppStoragePaths> forDirectory(Directory root) async {
    final AppStoragePaths paths = AppStoragePaths._(root);

    await paths.databaseDir.create(recursive: true);
    await paths.productImagesDir.create(recursive: true);
    await paths.workerImagesDir.create(recursive: true);
    await paths.exportsDir.create(recursive: true);
    await paths.backupsDir.create(recursive: true);

    return paths;
  }
}
