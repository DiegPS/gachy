import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Centralized application paths service.
/// Resolves paths according to Windows standard application data guidelines:
/// Conceptually `%LOCALAPPDATA%\Wishi\`.
///
class AppPaths {
  AppPaths._();

  static const String _directoryName = 'Wishi';
  static String? _overrideBaseDir;
  static String? _testProcessBaseDir;

  /// Allows setting an override base directory (e.g. for testing or isolated environments).
  static void setOverrideBaseDirectory(String? path) {
    _overrideBaseDir = path;
  }

  /// Installs the safety root used by Flutter's global test bootstrap.
  /// Application code never calls this method.
  static void setTestProcessBaseDirectory(String? path) {
    _testProcessBaseDir = path;
  }

  /// Resolves the root application data directory.
  static Future<Directory> get baseDirectory async {
    if (_overrideBaseDir != null) {
      final dir = Directory(_overrideBaseDir!);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }

    if (_testProcessBaseDir != null) {
      final dir = Directory(_testProcessBaseDir!);
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    }

    if (Platform.isWindows) {
      final localAppData = Platform.environment['LOCALAPPDATA'];
      if (localAppData != null && localAppData.isNotEmpty) {
        final dir = Directory(p.join(localAppData, _directoryName));
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
        return dir;
      }
    }

    // Fallback for non-Windows or if LOCALAPPDATA is undefined
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, _directoryName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Directory containing the SQLite database files.
  static Future<Directory> get databaseDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'database'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// The primary SQLite database file (`%LOCALAPPDATA%\Wishi\wish_tracker.db`).
  ///
  /// The filename stays stable so renamed installations can open the existing
  /// database without a schema or data migration.
  static Future<File> get databaseFile async {
    final base = await baseDirectory;
    return File(p.join(base.path, 'wish_tracker.db'));
  }

  /// The demo SQLite database file used when running in demo/fixture mode.
  static Future<File> get demoDatabaseFile async {
    final base = await baseDirectory;
    return File(p.join(base.path, 'wish_tracker_demo.db'));
  }

  /// Helper to get the correct database file based on demo flag.
  static Future<File> getDatabaseFile({bool isDemo = false}) async {
    return isDemo ? demoDatabaseFile : databaseFile;
  }

  /// Calculates the aggregate storage footprint of the SQLite database
  /// including the main database file, Write-Ahead Log (-wal), and Shared Memory (-shm).
  static Future<int> getDatabaseStorageFootprintBytes({
    bool isDemo = false,
  }) async {
    final dbFile = await getDatabaseFile(isDemo: isDemo);
    int totalBytes = 0;
    if (await dbFile.exists()) {
      totalBytes += await dbFile.length();
    }
    final walFile = File('${dbFile.path}-wal');
    if (await walFile.exists()) {
      totalBytes += await walFile.length();
    }
    final shmFile = File('${dbFile.path}-shm');
    if (await shmFile.exists()) {
      totalBytes += await shmFile.length();
    }
    return totalBytes;
  }

  /// Directory for local SQLite snapshots and exported archives.
  static Future<Directory> get backupDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'backups'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Directory for diagnostic and application logs.
  static Future<Directory> get logsDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'logs'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
