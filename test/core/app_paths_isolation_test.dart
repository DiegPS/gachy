import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:wish_tracker/core/paths/app_paths.dart';

void main() {
  test(
    'tests never fall back to the real Wishi application directory',
    () async {
      AppPaths.setOverrideBaseDirectory(null);

      final resolved = await AppPaths.baseDirectory;
      final realLocalPath = p.join(
        Platform.environment['LOCALAPPDATA'] ?? '',
        'Wishi',
      );

      expect(p.equals(resolved.path, realLocalPath), isFalse);
      expect(resolved.path, contains('wishi_test_suite_'));
    },
  );

  test('clean 1.0 paths use only Wishi-branded database names', () async {
    expect(p.basename((await AppPaths.databaseFile).path), 'wishi.db');
    expect(p.basename((await AppPaths.demoDatabaseFile).path), 'wishi_demo.db');
  });
}
