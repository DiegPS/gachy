import 'dart:io';

import 'package:path/path.dart' as p;

class WebCacheNotFoundException implements Exception {
  final String message;
  final String? searchedDir;

  const WebCacheNotFoundException([
    this.message = 'Could not find Genshin Wish History cache (data_2).\nPlease open Genshin Impact, open the Wish menu, open Wish History, then try again.',
    this.searchedDir,
  ]);

  @override
  String toString() =>
      searchedDir != null ? '$message (Searched: $searchedDir)' : message;
}

class WebCacheLocator {
  WebCacheLocator._();

  /// Locates the active `data_2` cache file inside [gameDataDir]/webCaches.
  /// Iterates subdirectories ordered newest by last modified date.
  static Future<String> locateData2File(
    String gameDataDir, {
    String gameName = 'Genshin Impact',
    String historyName = 'Wish History',
  }) async {
    final webCachesDir = Directory(p.join(gameDataDir, 'webCaches'));
    if (!await webCachesDir.exists()) {
      throw WebCacheNotFoundException(
        'The webCaches folder does not exist.\nPlease open $gameName, open $historyName, then try again.',
        webCachesDir.path,
      );
    }

    // List subdirectories (e.g. 2.54.0.0, 2.52.0.0, etc.)
    final subdirs = <Directory>[];
    await for (final entity in webCachesDir.list(followLinks: false)) {
      if (entity is Directory) {
        subdirs.add(entity);
      }
    }

    if (subdirs.isNotEmpty) {
      // Sort descending by last modified date
      final dirsWithStats = await Future.wait(
        subdirs.map((d) async {
          final stat = await d.stat();
          return (dir: d, modified: stat.modified);
        }),
      );

      dirsWithStats.sort((a, b) => b.modified.compareTo(a.modified));

      String? fallbackCandidate;
      for (final entry in dirsWithStats) {
        final candidate = p.join(
          entry.dir.path,
          'Cache',
          'Cache_Data',
          'data_2',
        );
        final file = File(candidate);
        if (await file.exists()) {
          fallbackCandidate ??= p.normalize(candidate);
          try {
            if (await file.length() > 0) {
              return p.normalize(candidate);
            }
          } catch (_) {}
        }
      }

      if (fallbackCandidate != null) {
        return fallbackCandidate;
      }
    }

    // Legacy path check: <gameDataDir>/webCaches/Cache/Cache_Data/data_2
    final legacyPath = p.join(
      webCachesDir.path,
      'Cache',
      'Cache_Data',
      'data_2',
    );
    if (await File(legacyPath).exists()) {
      return p.normalize(legacyPath);
    }

    throw WebCacheNotFoundException(
      'Could not locate data_2 in any webCaches subfolder.\nPlease open $gameName, open $historyName, then try again.',
      webCachesDir.path,
    );
  }
}
