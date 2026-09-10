import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/importers/genshin/web_cache_locator.dart';

void main() {
  group('WebCacheLocator Unit Tests', () {
    late Directory tempRoot;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp(
        'web_cache_locator_test_',
      );
    });

    tearDown(() async {
      await tempRoot.delete(recursive: true);
    });

    test('Finds data_2 in newest version folder', () async {
      final webCaches = Directory('${tempRoot.path}/webCaches');
      await webCaches.create(recursive: true);

      // Create older version 2.45.0.0
      final v1 = Directory('${webCaches.path}/2.45.0.0/Cache/Cache_Data');
      await v1.create(recursive: true);
      final f1 = File('${v1.path}/data_2');
      await f1.writeAsString('old_cache');

      await Future.delayed(const Duration(milliseconds: 50));

      // Create newer version 2.54.0.0
      final v2 = Directory('${webCaches.path}/2.54.0.0/Cache/Cache_Data');
      await v2.create(recursive: true);
      final f2 = File('${v2.path}/data_2');
      await f2.writeAsString('new_cache');

      final foundPath = await WebCacheLocator.locateData2File(tempRoot.path);
      expect(foundPath.contains('2.54.0.0'), isTrue);
      expect(foundPath.endsWith('data_2'), isTrue);
    });

    test(
      'Throws WebCacheNotFoundException when webCaches folder does not exist',
      () async {
        expect(
          () => WebCacheLocator.locateData2File(tempRoot.path),
          throwsA(isA<WebCacheNotFoundException>()),
        );
      },
    );

    test('Throws WebCacheNotFoundException when data_2 does not exist in any subfolder', () async {
      final webCaches = Directory('${tempRoot.path}/webCaches');
      await webCaches.create(recursive: true);
      final v1 = Directory('${webCaches.path}/2.54.0.0/Cache/Cache_Data');
      await v1.create(recursive: true);
      // Notice: data_2 is not created

      expect(
        () => WebCacheLocator.locateData2File(tempRoot.path),
        throwsA(isA<WebCacheNotFoundException>()),
      );
    });

    test(
      'Finds data_2 in legacy path if version subdirectories are absent',
      () async {
        final legacyDir = Directory(
          '${tempRoot.path}/webCaches/Cache/Cache_Data',
        );
        await legacyDir.create(recursive: true);
        final f = File('${legacyDir.path}/data_2');
        await f.writeAsString('legacy_cache');

        final found = await WebCacheLocator.locateData2File(tempRoot.path);
        expect(found.endsWith('data_2'), isTrue);
      },
    );
  });
}
