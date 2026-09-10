import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/reference/banner_catalog.dart';
import 'package:wish_tracker/data/reference/feed/banner_catalog_reconciler.dart';
import 'package:wish_tracker/data/reference/feed/banner_feed_provider.dart';
import 'package:wish_tracker/data/reference/feed/current_banner_watcher_models.dart';

void main() {
  group('CurrentBannerWatcher Feed Parser', () {
    test('parses realistic snapshot with pools 301, 400, and 302', () {
      final fixtureFile = File(
        'test/fixtures/reference/cbw_snapshot_real.json',
      );
      final jsonString = fixtureFile.readAsStringSync();
      final entries = BannerFeedProvider.parseFeedJson(jsonString);

      expect(entries, hasLength(3));

      final b301 = entries.firstWhere((e) => e.uigfPoolType == '301');
      expect(b301.announcementId, '1001');
      expect(b301.versionNumber, '7.0');
      expect(b301.orderNumber, 1);
      expect(b301.rawStartTime, '2026/09/10 18:00');
      expect(b301.rawEndTime, '2026/09/30 14:59');
      expect(b301.upOrangeList, ['10000150']);
      expect(b301.upPurpleList, ['10000043', '10000031', '10000032']);
      expect(b301.getBannerName('es'), 'Danza del Lirio Helado');
      expect(b301.getBannerName('en-us'), 'Dance of the Frozen Lily');

      final b400 = entries.firstWhere((e) => e.uigfPoolType == '400');
      expect(b400.announcementId, '1002');
      expect(b400.primaryFeaturedItemId, '10000087'); // Neuvillette
      expect(b400.getBannerName('es'), 'Decreto de las Profundidades');

      final b302 = entries.firstWhere((e) => e.uigfPoolType == '302');
      expect(b302.announcementId, '1003');
      expect(b302.upOrangeList, ['11516', '12513']);
      expect(b302.upPurpleList, ['11401', '12401', '13401']);
    });

    test('parses snapshot with Chronicled Wish pool 500', () {
      final fixtureFile = File(
        'test/fixtures/reference/cbw_snapshot_with_500.json',
      );
      final jsonString = fixtureFile.readAsStringSync();
      final entries = BannerFeedProvider.parseFeedJson(jsonString);

      expect(entries, hasLength(1));
      final b500 = entries.first;
      expect(b500.uigfPoolType, '500');
      expect(b500.announcementId, '2001');
      expect(b500.upOrangeList, hasLength(5));
      expect(b500.upPurpleList, hasLength(3));
      expect(b500.getBannerName('es'), 'Balada de la Brisa Matutina');
      expect(b500.getBannerName('en-us'), 'Ode to the Dawn Breeze');
    });

    test('strictly preserves unanchored wall-clock strings without OS timezone shifts', () {
      final fixtureFile = File(
        'test/fixtures/reference/cbw_snapshot_real.json',
      );
      final jsonString = fixtureFile.readAsStringSync();
      final entries = BannerFeedProvider.parseFeedJson(jsonString);
      final entry = entries.first;

      // The raw string must remain pristine
      expect(entry.rawStartTime, '2026/09/10 18:00');
      expect(entry.rawEndTime, '2026/09/30 14:59');
    });
  });

  group('BannerCatalogReconciler Additive Reconciliation', () {
    late BannerCatalogReconciler reconciler;

    setUp(() {
      reconciler = BannerCatalogReconciler();
    });

    test('remote omissions NEVER delete existing historical banners', () {
      final historical = BannerCatalog.historicalBanners;
      expect(historical.length, greaterThanOrEqualTo(15));

      // Remote snapshot only contains a single banner (announcement 1001)
      final remoteSnapshot = [
        CurrentBannerWatcherEntry(
          announcementId: '1001',
          versionNumber: '7.0',
          orderNumber: 1,
          uigfPoolType: '301',
          rawStartTime: '2026/09/10 18:00',
          rawEndTime: '2026/09/30 14:59',
          upOrangeList: const ['10000150'],
          upPurpleList: const [],
          localizedNames: const {'en-us': 'Test Banner'},
          localizedImages: const {},
        ),
      ];

      final reconciled = reconciler.reconcile(
        historicalBanners: historical,
        remoteEntries: remoteSnapshot,
      );

      // All historical banners must still be present
      for (final h in historical) {
        expect(
          reconciled.any((b) => b.id == h.id),
          isTrue,
          reason: 'Historical banner ${h.id} was accidentally removed',
        );
      }

      // Plus the new dynamic candidate
      expect(reconciled.length, historical.length + 1);
      expect(reconciled.any((b) => b.id == 'banner_cbw_1001'), isTrue);
    });

    test('catalog registration does not duplicate the historical baseline', () {
      final historical = BannerCatalog.historicalBanners;
      final remoteSnapshot = [
        CurrentBannerWatcherEntry(
          announcementId: 'unique_dynamic',
          versionNumber: '99.0',
          orderNumber: 1,
          uigfPoolType: '301',
          rawStartTime: '2099/01/01 10:00',
          rawEndTime: '2099/01/21 10:00',
          upOrangeList: const ['10000150'],
          upPurpleList: const [],
          localizedNames: const {'en-us': 'Future Banner'},
          localizedImages: const {},
        ),
      ];

      final reconciled = reconciler.reconcile(
        historicalBanners: historical,
        remoteEntries: remoteSnapshot,
      );

      addTearDown(BannerCatalog.resetToHistorical);
      BannerCatalog.registerDynamicBanners(reconciled);

      final registered = BannerCatalog.registeredBanners;
      expect(
        registered.map((banner) => banner.id).toSet(),
        hasLength(registered.length),
      );
      expect(registered, hasLength(historical.length + 1));
    });

    test('returns both concurrent character slots and excludes weapons', () {
      final start = DateTime.utc(2098, 12, 1);
      final end = DateTime.utc(2099, 2, 1);
      final dynamicBanners = [
        BannerEntry.universal(
          id: 'future_character_400',
          version: '99.0',
          phase: 1,
          gachaType: '400',
          featuredItemId: 'character_b',
          featuredName: 'Character B',
          universalStartUtc: start,
          universalEndUtc: end,
        ),
        BannerEntry.universal(
          id: 'future_weapon_302',
          version: '99.0',
          phase: 1,
          gachaType: '302',
          featuredItemId: 'weapon_a',
          featuredName: 'Weapon A',
          universalStartUtc: start,
          universalEndUtc: end,
        ),
        BannerEntry.universal(
          id: 'future_character_301',
          version: '99.0',
          phase: 1,
          gachaType: '301',
          featuredItemId: 'character_a',
          featuredName: 'Character A',
          universalStartUtc: start,
          universalEndUtc: end,
        ),
      ];

      addTearDown(BannerCatalog.resetToHistorical);
      BannerCatalog.registerDynamicBanners(dynamicBanners);

      final active = BannerCatalog.findActiveCharacterBannersAt(
        wishTimeUtc: DateTime.utc(2099, 1, 1),
        region: ServerRegion.america,
      );

      expect(active.map((banner) => banner.gachaType), ['301', '400']);
      expect(active.map((banner) => banner.featuredName), [
        'Character A',
        'Character B',
      ]);
    });

    test('resolves Flins and Ineffa as the active 7.0 Phase 2 pair', () {
      final active = BannerCatalog.findActiveCharacterBannersAt(
        wishTimeUtc: DateTime.utc(2026, 9, 8, 18),
        region: ServerRegion.america,
      );

      expect(active.map((banner) => banner.gachaType), ['301', '400']);
      expect(active.map((banner) => banner.featuredName), ['Flins', 'Ineffa']);
      expect(active.map((banner) => banner.featuredItemId), [
        '10000120',
        '10000116',
      ]);
    });

    test(
      'resolves both featured weapons for the active 7.0 Phase 2 banner',
      () {
        final active = BannerCatalog.findActiveBanner(
          wishTimeUtc: DateTime.utc(2026, 9, 8, 18),
          gachaType: '302',
          region: ServerRegion.america,
        );

        expect(active, isNotNull);
        expect(active!.featuredName, 'Bloodsoaked Ruins');
        expect(active.featuredItemId, '13516');
        expect(active.secondaryFeaturedName, 'Fractured Halo');
        expect(active.secondaryFeaturedItemId, '13515');
      },
    );

    test('keeps both weapon IDs when reconciling a remote banner', () {
      final remote = CurrentBannerWatcherEntry(
        announcementId: 'dual_weapon',
        versionNumber: '99.0',
        orderNumber: 1,
        uigfPoolType: '302',
        rawStartTime: '2099/01/01 10:00',
        rawEndTime: '2099/01/21 10:00',
        upOrangeList: const ['13516', '13515'],
        upPurpleList: const [],
        localizedNames: const {'en-us': 'Epitome Invocation'},
        localizedImages: const {},
      );

      final result = reconciler.reconcile(
        historicalBanners: const [],
        remoteEntries: [remote],
      );

      expect(result.single.featuredName, 'Bloodsoaked Ruins');
      expect(result.single.secondaryFeaturedName, 'Fractured Halo');
      expect(result.single.secondaryFeaturedItemId, '13515');
    });

    test('preserves audited historical intervals when remote dates contradict truth', () {
      // Historical: banner_1_3_keqing is in 2021-02-17
      // Remote snapshot claims Keqing banner was in 2026-02-17 (conflict > 24 hours)
      final historical = [
        BannerEntry.serverRelative(
          id: 'banner_1_3_keqing',
          version: '1.3',
          phase: 2,
          gachaType: '301',
          featuredItemId: '10000042',
          featuredName: 'Keqing',
          serverRelativeStart: DateTime.utc(2021, 2, 17, 18, 0, 0),
          serverRelativeEnd: DateTime.utc(2021, 3, 2, 15, 59, 59),
        ),
      ];

      final conflictingRemote = [
        CurrentBannerWatcherEntry(
          announcementId: 'conflicting_keqing',
          versionNumber: '1.3',
          orderNumber: 2,
          uigfPoolType: '301',
          rawStartTime: '2026/02/17 18:00', // 5 years later!
          rawEndTime: '2026/03/02 15:59',
          upOrangeList: const ['10000042'],
          upPurpleList: const [],
          localizedNames: const {'en-us': 'Dance of Lanterns'},
          localizedImages: const {},
        ),
      ];

      final reconciled = reconciler.reconcile(
        historicalBanners: historical,
        remoteEntries: conflictingRemote,
      );

      // Historical interval preserved
      expect(reconciled.length, 1);
      expect(reconciled.first.id, 'banner_1_3_keqing');
      expect(
        reconciled.first.getStartUtc(region: ServerRegion.america).year,
        2021,
      );

      // ReferenceDataConflict recorded
      expect(reconciler.recordedConflicts, hasLength(1));
      expect(reconciler.recordedConflicts.first.rawItemId, '10000042');
      expect(
        reconciler.recordedConflicts.first.description,
        contains('differs by'),
      );
    });

    test('rejects malformed remote entries where start is not before end', () {
      final invalidRemote = [
        CurrentBannerWatcherEntry(
          announcementId: '9999',
          versionNumber: '7.0',
          orderNumber: 1,
          uigfPoolType: '301',
          rawStartTime: '2026/09/30 18:00',
          rawEndTime: '2026/09/10 14:59', // End is BEFORE start!
          upOrangeList: const ['10000150'],
          upPurpleList: const [],
          localizedNames: const {'en-us': 'Broken Interval'},
          localizedImages: const {},
        ),
      ];

      final reconciled = reconciler.reconcile(
        historicalBanners: const [],
        remoteEntries: invalidRemote,
      );

      expect(reconciled, isEmpty);
      expect(reconciler.recordedConflicts, hasLength(1));
      expect(
        reconciler.recordedConflicts.first.description,
        contains('is not before end'),
      );
    });
  });
}
