import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/importers/uigf/models/uigf_42_info.dart';
import 'package:wish_tracker/data/importers/uigf/validation/uigf_42_validator.dart';
import 'package:wish_tracker/data/importers/uigf/validation/uigf_validation_result.dart';
import 'package:wish_tracker/data/importers/uigf/mappers/uigf_time_mapper.dart';
import 'package:wish_tracker/data/importers/uigf/service/uigf_42_importer.dart';
import 'package:wish_tracker/data/importers/uigf/service/uigf_transfer_service.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';

void main() {
  const importer = Uigf42Importer();

  group('UIGF 4.2 Specification Compliance Suite', () {
    test(
      'Point 1: Standard acronym is Uniformed Interchangeable GachaLog Format',
      () {
        expect(
          Uigf42Info.standardFormatName,
          'Uniformed Interchangeable GachaLog Format',
        );
        expect(Uigf42Info.currentSpecVersion, 'v4.2');
      },
    );

    test('Point 2: item_id in hk4e - missing key is fatal, empty string is warning only', () {
      // Missing item_id key
      final missingItemIdWish = {
        'uigf_gacha_type': '301',
        'gacha_type': '301',
        'count': '1',
        'time': '2024-01-10 18:25:30',
        'id': '1704911130000000001',
      };
      final missingRes = Uigf42Validator.validateHk4eWish(
        missingItemIdWish,
        r'$.hk4e[0].list[0]',
      );
      expect(missingRes.isValid, isFalse);
      expect(
        missingRes.issues.any((i) => i.code == 'MISSING_ITEM_ID_FIELD'),
        isTrue,
      );

      // Empty string item_id
      final emptyItemIdWish = {
        'uigf_gacha_type': '301',
        'gacha_type': '301',
        'item_id': '',
        'count': '1',
        'time': '2024-01-10 18:25:30',
        'id': '1704911130000000001',
      };
      final emptyRes = Uigf42Validator.validateHk4eWish(
        emptyItemIdWish,
        r'$.hk4e[0].list[0]',
      );
      expect(emptyRes.isValid, isTrue); // Structurally valid!
      expect(
        emptyRes.issues.any(
          (i) =>
              i.severity == UigfIssueSeverity.warning &&
              i.code == 'EMPTY_ITEM_ID',
        ),
        isTrue,
      );

      // hk4e_ugc: item_id must be non-empty numeric
      final ugcEmptyItemId = {
        'id': '1000000000000000001',
        'schedule_id': '2001',
        'item_type': 'Miliastra Module',
        'item_id': '',
        'item_name': 'Wonderland Core',
        'rank_type': '5',
        'time': '2024-04-01 12:00:00',
        'op_gacha_type': '1000',
      };
      final ugcRes = Uigf42Validator.validateHk4eUgcRecord(
        ugcEmptyItemId,
        r'$.hk4e_ugc[0].list[0]',
      );
      expect(ugcRes.isValid, isFalse);
      expect(ugcRes.issues.any((i) => i.code == 'UGC_INVALID_ITEM_ID'), isTrue);
    });

    test('Point 3: id must be a string of 1 to 19 digits', () {
      // Valid IDs: 1 digit, 19 digits
      expect(Uigf42Validator.validateRecordId('1'), isTrue);
      expect(Uigf42Validator.validateRecordId('1704911130000000001'), isTrue);

      // Invalid IDs: empty, 20 digits, letters, symbols
      expect(Uigf42Validator.validateRecordId(''), isFalse);
      expect(Uigf42Validator.validateRecordId('12345678901234567890'), isFalse);
      expect(Uigf42Validator.validateRecordId('abc12345'), isFalse);
      expect(Uigf42Validator.validateRecordId('-12345'), isFalse);
    });

    test('Point 4: count must be a String ("1"), not int', () {
      final intCountWish = {
        'uigf_gacha_type': '301',
        'gacha_type': '301',
        'item_id': '10000072',
        'count': 1, // Invalid!
        'time': '2024-01-10 18:25:30',
        'id': '1704911130000000001',
      };
      final res = Uigf42Validator.validateHk4eWish(
        intCountWish,
        r'$.hk4e[0].list[0]',
      );
      expect(res.isValid, isFalse);
      expect(res.issues.any((i) => i.code == 'INVALID_COUNT_TYPE'), isTrue);
    });

    test('Point 5: Strict real calendar validation for time', () {
      // Valid leap year day: Feb 29, 2024
      expect(
        Uigf42Validator.validateCalendarTime('2024-02-29 12:00:00'),
        isTrue,
      );

      // Invalid non-leap year day: Feb 29, 2023
      expect(
        Uigf42Validator.validateCalendarTime('2023-02-29 12:00:00'),
        isFalse,
      );

      // Invalid impossible date: Feb 30
      expect(
        Uigf42Validator.validateCalendarTime('2024-02-30 12:00:00'),
        isFalse,
      );

      // Invalid impossible date: April 31
      expect(
        Uigf42Validator.validateCalendarTime('2024-04-31 12:00:00'),
        isFalse,
      );

      // Invalid hour / minute / second
      expect(
        Uigf42Validator.validateCalendarTime('2024-01-10 24:00:00'),
        isFalse,
      );
      expect(
        Uigf42Validator.validateCalendarTime('2024-01-10 12:60:00'),
        isFalse,
      );
      expect(
        Uigf42Validator.validateCalendarTime('2024-01-10 12:00:60'),
        isFalse,
      );
    });

    test('Point 6: Timezone invariance without OS timezone pollution', () {
      // America (offset -5): 2024-01-10 18:00:00 local is 2024-01-10 23:00:00 UTC
      final utcAmerica = UigfTimeMapper.parseToUtc('2024-01-10 18:00:00', -5);
      expect(utcAmerica.year, 2024);
      expect(utcAmerica.month, 1);
      expect(utcAmerica.day, 10);
      expect(utcAmerica.hour, 23);
      expect(utcAmerica.minute, 0);

      // Format back to local America (-5)
      final localFormatted = UigfTimeMapper.formatFromUtc(utcAmerica, -5);
      expect(localFormatted, '2024-01-10 18:00:00');

      // Format same instant to Asia (+8): 2024-01-10 23:00 UTC + 8 hours = 2024-01-11 07:00:00
      final asiaFormatted = UigfTimeMapper.formatFromUtc(utcAmerica, 8);
      expect(asiaFormatted, '2024-01-11 07:00:00');
    });

    test('Point 7: Miliastra Wonderland (hk4e_ugc) validation & op_gacha_type whitelist', () {
      final validUgc = {
        'id': '1000000000000000001',
        'schedule_id': '2001',
        'item_type': 'Miliastra Module',
        'item_id': '90001',
        'item_name': 'Wonderland Core',
        'rank_type': '5',
        'time': '2024-04-01 12:00:00',
        'op_gacha_type': '1000',
      };
      expect(
        Uigf42Validator.validateHk4eUgcRecord(validUgc, r'$').isValid,
        isTrue,
      );

      final invalidOpGacha = Map<String, dynamic>.from(validUgc)
        ..['op_gacha_type'] = '99999';
      final invalidRes = Uigf42Validator.validateHk4eUgcRecord(
        invalidOpGacha,
        r'$',
      );
      expect(invalidRes.isValid, isFalse);
      expect(
        invalidRes.issues.any((i) => i.code == 'UGC_INVALID_OP_GACHA_TYPE'),
        isTrue,
      );
    });

    test('Point 8: Multi-game document parsing (info only or other games without hk4e)', () {
      const multiGameJson = '''
      {
        "info": {
          "version": "v4.2",
          "export_timestamp": 1740873600,
          "export_app": "External Multi Game Tracker",
          "export_app_version": "2.0.0"
        },
        "hkrpg": [
          {
            "uid": "100000001",
            "timezone": 8,
            "list": []
          }
        ]
      }
      ''';
      final result = importer.parseAndValidate(multiGameJson);
      expect(result.validation.isValid, isTrue);
      expect(result.document, isNotNull);
      expect(result.document!.hasGenshinData, isFalse);
      expect(result.document!.hasUgcData, isFalse);
    });

    test('Point 9: Unknown future fields are preserved in open maps', () {
      final file = File(
        'test/fixtures/uigf/fixture_o_unknown_future_fields.json',
      );
      final jsonStr = file.readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);

      expect(result.validation.isValid, isTrue);
      final doc = result.document!;
      expect(doc.rawExtensions['future_game_root_container'], isNotNull);
      expect(doc.info.rawExtensions['future_meta_tag'], 42);

      final wish = doc.hk4e!.first.list.first;
      expect(wish.rawExtensions['future_wish_field'], isA<Map>());
      expect(
        (wish.rawExtensions['future_wish_field'] as Map)['pity_at_the_time'],
        63,
      );
    });
  });

  group('UIGF 4.2 Hand-Authored Test Fixtures Suite (A through O)', () {
    test('Fixture A: Single America account parses cleanly', () {
      final jsonStr = File('test/fixtures/uigf/fixture_a_single_america.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      expect(result.document!.hk4e!.length, 1);
      expect(result.document!.hk4e!.first.list.length, 3);
    });

    test('Fixture B: Multi-account parses cleanly', () {
      final jsonStr = File('test/fixtures/uigf/fixture_b_multi_account.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      expect(result.document!.hk4e!.length, 2);
      expect(result.document!.hk4e![0].uid, '600123456');
      expect(result.document!.hk4e![1].uid, '700654321');
    });

    test('Fixture C: 301 and 400 gacha types preserved', () {
      final jsonStr = File('test/fixtures/uigf/fixture_c_301_400_records.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      final list = result.document!.hk4e!.first.list;
      expect(list[0].gachaType, '301');
      expect(list[0].uigfGachaType, '301');
      expect(list[1].gachaType, '400');
      expect(list[1].uigfGachaType, '301');
    });

    test('Fixture D: Weapon banner 302', () {
      final jsonStr = File('test/fixtures/uigf/fixture_d_weapon_302.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      expect(result.document!.hk4e!.first.list.first.uigfGachaType, '302');
    });

    test('Fixture E: Chronicled wish 500', () {
      final jsonStr = File('test/fixtures/uigf/fixture_e_chronicled_500.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      expect(result.document!.hk4e!.first.list.first.uigfGachaType, '500');
    });

    test('Fixture F: Different timezone (+8)', () {
      final jsonStr = File(
        'test/fixtures/uigf/fixture_f_different_timezone.json',
      ).readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      expect(result.document!.hk4e!.first.timezone, 8);
    });

    test('Fixture G: Strictly required fields only parses cleanly', () {
      final jsonStr = File(
        'test/fixtures/uigf/fixture_g_min_required_fields.json',
      ).readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      final wish = result.document!.hk4e!.first.list.first;
      expect(wish.name, isNull);
      expect(wish.rankType, isNull);
      expect(wish.itemType, isNull);
      expect(wish.itemId, '10000003');
    });

    test('Fixture H: Full optional fields and extensions', () {
      final jsonStr = File(
        'test/fixtures/uigf/fixture_h_full_optional_fields.json',
      ).readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      final wish = result.document!.hk4e!.first.list.first;
      expect(wish.rawExtensions['extra_companion_flag'], 'lucky_pull');
    });

    test('Fixture J: Multi-year historical wishes', () {
      final jsonStr = File(
        'test/fixtures/uigf/fixture_j_older_historical_wishes.json',
      ).readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      expect(result.document!.hk4e!.first.list.length, 4);
    });

    test('Fixture K: Miliastra UGC data isolated', () {
      final jsonStr = File('test/fixtures/uigf/fixture_k_miliastra_ugc.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isTrue);
      expect(result.document!.hk4eUgc, isNotNull);
      expect(result.document!.hk4eUgc!.first.list.length, 2);
    });

    test('Fixture L: Malformed JSON is detected and reports fatal error', () {
      final jsonStr = File('test/fixtures/uigf/fixture_l_malformed_json.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isFalse);
      expect(result.document, isNull);
      expect(
        result.validation.issues.any((i) => i.code == 'MALFORMED_JSON'),
        isTrue,
      );
    });

    test('Fixture M: Invalid record ID (>19 digits) reports fatal error', () {
      final jsonStr = File(
        'test/fixtures/uigf/fixture_m_invalid_record_id.json',
      ).readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isFalse);
      expect(
        result.validation.issues.any((i) => i.code == 'INVALID_RECORD_ID'),
        isTrue,
      );
    });

    test('Fixture N: Invalid calendar date (Feb 29 on non-leap year) reports fatal error', () {
      final jsonStr = File('test/fixtures/uigf/fixture_n_invalid_time.json')
          .readAsStringSync();
      final result = importer.parseAndValidate(jsonStr);
      expect(result.validation.isValid, isFalse);
      expect(
        result.validation.issues.any((i) => i.code == 'INVALID_TIME'),
        isTrue,
      );
    });
  });

  group('UIGF 4.2 SQLite Persistence & Restart Round-Trip Suite', () {
    late AppDatabase db;
    late DriftAccountRepository accountRepo;
    late DriftWishRepository wishRepo;
    late UigfTransferService transferService;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      accountRepo = DriftAccountRepository(db);
      wishRepo = DriftWishRepository(db);
      transferService = UigfTransferService(
        wishRepository: wishRepo,
        accountRepository: accountRepo,
        database: db,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('Imports Fixture A, verifies wishes saved in SQLite and deduplicates with Fixture I', () async {
      // 1. Initial Import of Fixture A (3 wishes)
      final jsonA = File('test/fixtures/uigf/fixture_a_single_america.json')
          .readAsStringSync();
      final parsedA = transferService.inspectUigfFile(jsonA);
      expect(parsedA.validation.isValid, isTrue);

      final execA = await transferService.commitUigfImport(
        document: parsedA.document!,
      );
      expect(execA.isSuccess, isTrue);
      expect(execA.wishesInserted, 3);
      expect(execA.duplicateWishes, 0);

      // Verify account was created
      final accounts = await accountRepo.getAllAccounts();
      expect(accounts.length, 1);
      expect(accounts.first.uid, '600123456');

      // Verify wishes in SQLite
      final wishes = await wishRepo.getWishes(
        accountId: accounts.first.internalId,
      );
      expect(wishes.length, 3);

      // 2. Duplicate import of Fixture I (3 duplicate wishes + 1 new wish)
      final jsonI = File('test/fixtures/uigf/fixture_i_duplicate_import.json')
          .readAsStringSync();
      final parsedI = transferService.inspectUigfFile(jsonI);
      final execI = await transferService.commitUigfImport(
        document: parsedI.document!,
      );

      expect(execI.isSuccess, isTrue);
      expect(execI.wishesInserted, 1); // Only the new wish inserted
      expect(
        execI.duplicateWishes,
        3,
      ); // 3 existing wishes detected as duplicates
      expect(execI.conflictWishes, 0);

      final totalWishes = await wishRepo.getWishes(
        accountId: accounts.first.internalId,
      );
      expect(totalWishes.length, 4);
    });

    test('Imports Miliastra Wonderland (hk4e_ugc) and verifies strict isolation from normal wishes', () async {
      final jsonK = File('test/fixtures/uigf/fixture_k_miliastra_ugc.json')
          .readAsStringSync();
      final parsedK = transferService.inspectUigfFile(jsonK);
      expect(parsedK.validation.isValid, isTrue);

      final execK = await transferService.commitUigfImport(
        document: parsedK.document!,
      );
      expect(execK.isSuccess, isTrue);
      expect(execK.ugcRecordsInserted, 2);
      expect(
        execK.wishesInserted,
        0,
      ); // ZERO wishes inserted into standard table!

      // Query ugc_records table directly
      final ugcRows = await db.ugcRecordDao.getRecordsForUid('600123456');
      expect(ugcRows.length, 2);
      expect(ugcRows.first.itemName, 'Wonderland Core');
      expect(ugcRows.first.opGachaType, '1000');

      // Standard wishes table must remain completely empty!
      final standardWishes = await db.select(db.wishesTable).get();
      expect(standardWishes, isEmpty);
    });

    test('Round-trip export: Imported data can be exported back to valid UIGF 4.2 JSON', () async {
      // 1. Import Fixture A and Fixture K
      final jsonA = File('test/fixtures/uigf/fixture_a_single_america.json')
          .readAsStringSync();
      final jsonK = File('test/fixtures/uigf/fixture_k_miliastra_ugc.json')
          .readAsStringSync();

      await transferService.commitUigfImport(
        document: transferService.inspectUigfFile(jsonA).document!,
      );
      await transferService.commitUigfImport(
        document: transferService.inspectUigfFile(jsonK).document!,
      );

      final accounts = await accountRepo.getAllAccounts();
      expect(accounts.length, 1);

      // 2. Export account to UIGF 4.2
      final exportSummary = await transferService.exportAccountsToUigf(
        accountIds: [accounts.first.internalId],
        now: DateTime.utc(2025, 1, 1),
      );

      expect(exportSummary.totalAccounts, 1);
      expect(exportSummary.totalWishes, 3);
      expect(exportSummary.totalUgcRecords, 2);

      // 3. Re-validate exported JSON with Uigf42Importer
      final reimport = transferService.inspectUigfFile(
        exportSummary.jsonString,
      );
      expect(reimport.validation.isValid, isTrue);
      expect(reimport.document!.info.version, 'v4.2');
      expect(reimport.document!.hk4e!.first.list.length, 3);
      expect(reimport.document!.hk4eUgc!.first.list.length, 2);
    });
  });
}
