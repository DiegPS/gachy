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
    expect(health.schemaVersion, 1);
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
}
