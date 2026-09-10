import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/app_database.dart';

void main() {
  group('Schema v4 -> v5 Migration: Selective Legacy Provenance Repair', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting();
    });

    tearDown(() async {
      await db.close();
    });

    test('Safely clears synthetic "es" on legacy cohort while strictly preserving authentic captured raw_lang = "es"', () async {
      // 1. Setup account
      await db.customStatement('''
        INSERT INTO accounts (id, uid, server, nickname, created_at, last_used_at)
        VALUES ('acc_test', '100000001', 'America', 'Traveler', 1700000000, 1700000000);
      ''');

      // 2. Setup import sessions:
      // - session A: known pre-tracking legacy development session
      // - session B: session with legacy_ prefix
      // - session C: authentic captured Spanish session
      await db.customStatement('''
        INSERT INTO import_sessions (id, account_id, source, source_lang, started_at, status)
        VALUES
          ('import_session_1788671618448', 'acc_test', 'automatic', 'es', 1700000000, 'completed'),
          ('legacy_import_session_batch1', 'acc_test', 'automatic', 'es', 1700000100, 'completed'),
          ('import_session_authentic_es_2026', 'acc_test', 'uigf', 'es', 1700000200, 'completed');
      ''');

      // 3. Setup wishes:
      // - w1: legacy dev session wish with synthetic 'es'
      // - w2: legacy wish with null session and synthetic 'es'
      // - w3: legacy_ prefix session wish with synthetic 'es'
      // - w4: authentic wish with verified captured 'es'
      // - w5: authentic wish with verified captured 'en'
      await db.customStatement('''
        INSERT INTO wishes (
          id, account_id, time, item_name, item_type, rarity, gacha_type, banner_type,
          source, import_session_id, raw_lang, pity, result, created_at
        ) VALUES
          ('w_legacy_dev', 'acc_test', 1700000010, 'Garrote del Debate', 'weapon', 3, '301', 'character_event', 'automatic', 'import_session_1788671618448', 'es', 1, 'not_applicable', 1700000010),
          ('w_legacy_null_session', 'acc_test', 1700000020, 'Sacarosa', 'character', 4, '301', 'character_event', 'automatic', NULL, 'es', 5, 'not_applicable', 1700000020),
          ('w_legacy_prefix', 'acc_test', 1700000030, 'Mona', 'character', 5, '301', 'character_event', 'automatic', 'legacy_import_session_batch1', 'es', 75, 'off_banner', 1700000030),
          ('w_authentic_es', 'acc_test', 1700000210, 'Neuvillette', 'character', 5, '301', 'character_event', 'uigf', 'import_session_authentic_es_2026', 'es', 78, 'featured', 1700000210),
          ('w_authentic_en', 'acc_test', 1700000220, 'Furina', 'character', 5, '301', 'character_event', 'uigf', 'import_session_authentic_es_2026', 'en', 45, 'featured', 1700000220);
      ''');

      // 4. Execute the exact v4 -> v5 migration SQL statement
      const legacySessionIds = [
        'import_session_1788671618448',
        'import_session_1788706274616',
        'import_session_1788740964475',
      ];
      final quotedLegacyIds = legacySessionIds.map((id) => "'$id'").join(',');

      await db.customStatement('''
        UPDATE wishes
        SET raw_lang = NULL
        WHERE raw_lang = 'es'
          AND (
            import_session_id IS NULL
            OR import_session_id IN ($quotedLegacyIds)
            OR import_session_id LIKE 'legacy_%'
          );
      ''');

      await db.customStatement('''
        UPDATE import_sessions
        SET source_lang = NULL
        WHERE source_lang = 'es'
          AND (id IN ($quotedLegacyIds) OR id LIKE 'legacy_%');
      ''');

      // 5. Verify selective cleanup:
      // - Legacy wishes: synthetic 'es' -> NULL
      final wLegacyDev = await db
          .customSelect("SELECT raw_lang FROM wishes WHERE id = 'w_legacy_dev'")
          .getSingle();
      expect(
        wLegacyDev.read<String?>('raw_lang'),
        isNull,
        reason:
            'Known legacy session row must have synthetic "es" cleared to NULL',
      );

      final wLegacyNull = await db
          .customSelect(
            "SELECT raw_lang FROM wishes WHERE id = 'w_legacy_null_session'",
          )
          .getSingle();
      expect(
        wLegacyNull.read<String?>('raw_lang'),
        isNull,
        reason: 'Unlinked legacy row must have synthetic "es" cleared to NULL',
      );

      final wLegacyPrefix = await db
          .customSelect(
            "SELECT raw_lang FROM wishes WHERE id = 'w_legacy_prefix'",
          )
          .getSingle();
      expect(
        wLegacyPrefix.read<String?>('raw_lang'),
        isNull,
        reason: 'Legacy prefix session row must have synthetic "es" cleared to NULL',
      );

      // - Authentic wish with captured raw_lang = 'es': PRESERVED
      final wAuthenticEs = await db
          .customSelect(
            "SELECT raw_lang FROM wishes WHERE id = 'w_authentic_es'",
          )
          .getSingle();
      expect(
        wAuthenticEs.read<String?>('raw_lang'),
        'es',
        reason: 'Authentic captured raw_lang = "es" MUST NOT be wiped',
      );

      // - Authentic wish with captured raw_lang = 'en': PRESERVED
      final wAuthenticEn = await db
          .customSelect(
            "SELECT raw_lang FROM wishes WHERE id = 'w_authentic_en'",
          )
          .getSingle();
      expect(
        wAuthenticEn.read<String?>('raw_lang'),
        'en',
        reason: 'Authentic captured raw_lang = "en" must remain unchanged',
      );

      // - Import sessions
      final sLegacyDev = await db
          .customSelect(
            "SELECT source_lang FROM import_sessions WHERE id = 'import_session_1788671618448'",
          )
          .getSingle();
      expect(
        sLegacyDev.read<String?>('source_lang'),
        isNull,
        reason: 'Legacy session source_lang must be cleared to NULL',
      );

      final sLegacyPrefix = await db
          .customSelect(
            "SELECT source_lang FROM import_sessions WHERE id = 'legacy_import_session_batch1'",
          )
          .getSingle();
      expect(
        sLegacyPrefix.read<String?>('source_lang'),
        isNull,
        reason: 'Legacy prefix session source_lang must be cleared to NULL',
      );

      final sAuthentic = await db
          .customSelect(
            "SELECT source_lang FROM import_sessions WHERE id = 'import_session_authentic_es_2026'",
          )
          .getSingle();
      expect(
        sAuthentic.read<String?>('source_lang'),
        'es',
        reason: 'Authentic session source_lang = "es" MUST NOT be wiped',
      );
    });
  });
}
