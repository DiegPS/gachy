import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:wish_tracker/data/database/app_database.dart';

void main() {
  test(
    'schema 9 checkpoints migrate in place to durable gap evidence',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'wish_sync_v9_migration_',
      );
      final file = File('${directory.path}${Platform.pathSeparator}legacy.db');
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });

      final legacy = sqlite3.open(file.path);
      legacy.execute('PRAGMA user_version = 9;');
      legacy.execute('''
      CREATE TABLE wish_sync_checkpoints (
        account_id TEXT NOT NULL,
        gacha_type TEXT NOT NULL,
        anchor_wish_id TEXT,
        anchor_wish_time INTEGER,
        oldest_remote_wish_id TEXT,
        oldest_remote_wish_time INTEGER,
        last_successful_sync_at INTEGER NOT NULL,
        last_full_scan_at INTEGER,
        remote_window_exhausted INTEGER NOT NULL DEFAULT 0,
        known_remote_count INTEGER NOT NULL DEFAULT 0,
        manifest_digest TEXT NOT NULL,
        incremental_runs INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (account_id, gacha_type)
      );
    ''');
      legacy.execute('''
      INSERT INTO wish_sync_checkpoints (
        account_id, gacha_type, anchor_wish_id, last_successful_sync_at,
        remote_window_exhausted, known_remote_count, manifest_digest,
        incremental_runs
      ) VALUES ('acc_9736', '301', 'wish-anchor', 1788956000, 1, 61,
        'digest', 2);
    ''');
      legacy.dispose();

      final database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final version = await database
          .customSelect('PRAGMA user_version;')
          .getSingle();
      final checkpoint = await database
          .customSelect('SELECT * FROM wish_sync_checkpoints LIMIT 1')
          .getSingle();

      expect(version.read<int>('user_version'), 11);
      expect(checkpoint.read<String>('anchor_wish_id'), 'wish-anchor');
      expect(checkpoint.read<int>('known_remote_count'), 61);
      expect(checkpoint.read<String?>('unresolved_gap_digest'), isNull);
      expect(checkpoint.read<int>('unresolved_gap_count'), 0);
    },
  );
}
