import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  late Directory root;
  setUpAll(() async {
    root = await Directory.systemTemp.createTemp('wishi_test_suite_');
    AppPaths.setTestProcessBaseDirectory(root.path);
  });
  await testMain();
  tearDownAll(() async {
    AppPaths.setOverrideBaseDirectory(null);
    AppPaths.setTestProcessBaseDirectory(null);
    try {
      if (await root.exists()) await root.delete(recursive: true);
    } on FileSystemException {
      // Windows can release SQLite handles shortly after test teardown.
    }
  });
}
