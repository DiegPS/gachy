import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/database/demo_database_seeder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a clean production install is empty, durable, and isolated from demo data', () async {
    final root = await Directory.systemTemp.createTemp(
      'wish_tracker_clean_install_',
    );
    AppPaths.setOverrideBaseDirectory(root.path);
    addTearDown(() async {
      AppPaths.setOverrideBaseDirectory(null);
      if (await root.exists()) await root.delete(recursive: true);
    });

    var production = await AppDatabase.createProduction();
    var health = await production.getHealthInfo();
    expect(health.canOpen, isTrue);
    expect(health.schemaVersion, 11);
    expect(health.accountsCount, 0);
    expect(health.wishesCount, 0);
    await production.close();

    // Reopening proves the final schema is created directly and remains valid.
    production = await AppDatabase.createProduction();
    health = await production.getHealthInfo();
    expect(health.accountsCount, 0);
    expect(health.wishesCount, 0);
    await production.close();

    final demo = await AppDatabase.createProduction(isDemo: true);
    await demo.seedDemoData();
    final demoHealth = await demo.getHealthInfo();
    expect(demoHealth.accountsCount, greaterThan(0));
    expect(demoHealth.wishesCount, greaterThan(0));

    // Demo fixtures live in a different SQLite file and can never leak into the
    // real first-run database.
    await demo.close();
    production = await AppDatabase.createProduction();
    health = await production.getHealthInfo();
    expect(health.accountsCount, 0);
    expect(health.wishesCount, 0);
    expect(
      (await AppPaths.databaseFile).path,
      isNot((await AppPaths.demoDatabaseFile).path),
    );

    await production.close();
  });

  test('Wishi adopts an existing WishTracker data directory atomically', () async {
    final root = await Directory.systemTemp.createTemp(
      'wishi_brand_migration_',
    );
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final legacy = Directory(
      '${root.path}${Platform.pathSeparator}WishTracker',
    );
    await legacy.create(recursive: true);
    final legacyDatabase = File(
      '${legacy.path}${Platform.pathSeparator}wish_tracker.db',
    );
    await legacyDatabase.writeAsString('existing-user-data');
    final legacyCache = File(
      '${legacy.path}${Platform.pathSeparator}cache${Platform.pathSeparator}asset.bin',
    );
    await legacyCache.parent.create(recursive: true);
    await legacyCache.writeAsBytes([1, 2, 3]);

    final resolved = await AppPaths.resolveApplicationDirectory(root.path);

    expect(resolved.path, '${root.path}${Platform.pathSeparator}Wishi');
    expect(await legacy.exists(), isFalse);
    expect(
      await File('${resolved.path}${Platform.pathSeparator}wish_tracker.db')
          .readAsString(),
      'existing-user-data',
    );
    expect(
      await File(
        '${resolved.path}${Platform.pathSeparator}cache${Platform.pathSeparator}asset.bin',
      ).readAsBytes(),
      [1, 2, 3],
    );
  });
}
