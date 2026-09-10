// ignore_for_file: avoid_print
@Tags(['local-machine'])
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/guarantee_calculator.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';

void main() {
  test('authentic records never become unknown because banner metadata is absent', () async {
    final productionFile = await AppPaths.databaseFile;
    if (!await productionFile.exists()) return;

    final tempDirectory = await Directory.systemTemp.createTemp(
      'wish_tracker_outcome_audit_',
    );
    final cloneFile = File(p.join(tempDirectory.path, 'audit.db'));
    await productionFile.copy(cloneFile.path);

    final database = AppDatabase(NativeDatabase(cloneFile));
    try {
      final repository = DriftWishRepository(database);
      final accounts = await database.accountDao.getAllAccounts();
      expect(accounts, isNotEmpty);

      for (final account in accounts) {
        final uid = account.uid ?? '';
        final wishes = await repository.getWishes(
          accountId: account.id,
          limit: 100000,
        );
        final authenticCharacterFiveStars = wishes.where(
          (wish) =>
              wish.rarity == 5 &&
              (wish.gachaType == '301' || wish.gachaType == '400') &&
              wish.source != WishSource.manual &&
              wish.externalWishId?.trim().isNotEmpty == true,
        );

        final chronological = authenticCharacterFiveStars.toList()
          ..sort((a, b) => a.time.compareTo(b.time));
        final calculated = const PityCalculator().calculatePityChain(
          wishesChronologicalAscending: chronological,
          bannerType: BannerType.characterEvent,
          server: account.server,
          uid: uid,
        );
        final resolvedChronological = calculated.wishesWithCalculatedPity;
        expect(
          resolvedChronological.where(
            (wish) => wish.featuredStatus == FeaturedStatus.unknown,
          ),
          isEmpty,
          reason:
              'An authentic character-event 5-star must be classified from '
              'standard-pool membership, independently of banner schedules.',
        );
        final guarantee = const GuaranteeCalculator().determineGuaranteeState(
          wishesChronologicalAscending: resolvedChronological,
          bannerType: BannerType.characterEvent,
          server: account.server,
          uid: uid,
        );
        expect(guarantee, isNot(GuaranteeState.unknown));
        final uidSuffix = uid.length >= 2
            ? uid.substring(uid.length - 2)
            : '--';
        if (uidSuffix == '36' || uidSuffix == '72') {
          final odette = resolvedChronological
              .where((wish) => wish.itemName.toLowerCase() == 'odette')
              .last;
          expect(
            odette.radianceResolution,
            anyOf(
              RadianceResolution.possible,
              RadianceResolution.confirmed,
              RadianceResolution.notTriggered,
            ),
            reason: 'Odette must remain eligible for user confirmation.',
          );
          expect(
            odette.radianceReviewSuggested,
            isTrue,
            reason:
                'The two preceding loss/guarantee cycles must suggest review.',
          );
          print(
            'UID ending $uidSuffix: Odette=${odette.radianceResolution.name}, '
            'reviewSuggested=${odette.radianceReviewSuggested}',
          );
        }
        print(
          'UID ending $uidSuffix: '
          '${resolvedChronological.length} character 5-stars, guarantee=$guarantee',
        );
      }
    } finally {
      await database.close();
      await tempDirectory.delete(recursive: true);
    }
  });
}
