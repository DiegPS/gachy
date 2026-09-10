import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Centralized application paths service.
/// Resolves paths according to Windows standard application data guidelines:
/// Conceptually `%LOCALAPPDATA%\Wishi\`.
///
/// Existing pre-rename installations are migrated atomically from the legacy
/// `WishTracker` directory before SQLite is opened.
class AppPaths {
  AppPaths._();

  static const String _directoryName = 'Wishi';
  static const String _legacyDirectoryName = 'WishTracker';
  static String? _overrideBaseDir;

  /// Allows setting an override base directory (e.g. for testing or isolated environments).
  static void setOverrideBaseDirectory(String? path) {
    _overrideBaseDir = path;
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

    if (Platform.isWindows) {
      final localAppData = Platform.environment['LOCALAPPDATA'];
      if (localAppData != null && localAppData.isNotEmpty) {
        final dir = await resolveApplicationDirectory(localAppData);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
        return dir;
      }
    }

    // Fallback for non-Windows or if LOCALAPPDATA is undefined
    final support = await getApplicationSupportDirectory();
    final dir = await resolveApplicationDirectory(support.path);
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

  /// Resolves the branded directory and atomically adopts pre-Wishi data.
  /// Public so migration behavior can be verified without touching a user's
  /// real application-data directory.
  static Future<Directory> resolveApplicationDirectory(String parent) async {
    final current = Directory(p.join(parent, _directoryName));
    final legacy = Directory(p.join(parent, _legacyDirectoryName));
    final currentDatabase = File(p.join(current.path, 'wish_tracker.db'));
    final legacyDatabase = File(p.join(legacy.path, 'wish_tracker.db'));

    // Never replace a database that already exists under the new brand.
    if (await currentDatabase.exists()) return current;

    // Prefer the real legacy database over a partially-created empty Wishi
    // directory. If possible, move the whole directory atomically so caches,
    // snapshots, and reference data migrate together.
    if (await legacyDatabase.exists()) {
      if (!await current.exists()) {
        try {
          return await legacy.rename(current.path);
        } on FileSystemException {
          // Read-only media, antivirus, or another process may prevent the
          // rename. Continue using the legacy location rather than presenting
          // an empty database or risking a partial copy.
        }
      }
      return legacy;
    }

    if (!await current.exists() && await legacy.exists()) {
      try {
        return await legacy.rename(current.path);
      } on FileSystemException {
        return legacy;
      }
    }
    return current;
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
