import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages local application data directories for Wefcho-MS.
///
/// Never relies on temporary folders or the current working directory.
class AppStoragePaths {
  AppStoragePaths._(this.rootDir);

  final Directory rootDir;

  Directory get databaseDir => Directory(p.join(rootDir.path, 'database'));
  Directory get productImagesDir =>
      Directory(p.join(rootDir.path, 'images', 'products'));
  Directory get exportsDir => Directory(p.join(rootDir.path, 'exports'));
  Directory get backupsDir => Directory(p.join(rootDir.path, 'backups'));

  String get databaseFilePath => p.join(databaseDir.path, 'wefcho_ms.db');

  static Future<AppStoragePaths> initialize() async {
    final Directory appSupportDir = await getApplicationSupportDirectory();
    final Directory root = Directory(p.join(appSupportDir.path, 'wefcho_ms'));
    return forDirectory(root);
  }

  static Future<AppStoragePaths> forDirectory(Directory root) async {
    final AppStoragePaths paths = AppStoragePaths._(root);

    await paths.databaseDir.create(recursive: true);
    await paths.productImagesDir.create(recursive: true);
    await paths.exportsDir.create(recursive: true);
    await paths.backupsDir.create(recursive: true);

    return paths;
  }
}
