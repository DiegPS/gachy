import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/services/radiance_calculator.dart';

void main() {
  group('RadianceCalculator Tests', () {
    const calculator = RadianceCalculator();

    test('Empty history yields RadianceState.unknown', () {
      final result = calculator.evaluateRadiance(
        characterFiveStarsChronological: [],
      );
      expect(result.state, RadianceState.unknown);
      expect(result.counter, 0);
    });

    test('Single 50/50 loss yields counter 1', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 76,
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      final result = calculator.evaluateRadiance(
        characterFiveStarsChronological: wishes,
      );

      expect(result.state, RadianceState.normal);
      expect(result.lossStreak, 1);
      expect(result.counter, 1);
      expect(result.max, 3);
    });

    test('Two consecutive 50/50 losses yields counter 2', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 76,
          createdAt: DateTime(2026, 1, 1),
        ),
        Wish(
          id: 'w2',
          accountId: 'acc1',
          time: DateTime(2026, 1, 2),
          itemName: 'Qiqi',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 78,
          createdAt: DateTime(2026, 1, 2),
        ),
      ];

      final result = calculator.evaluateRadiance(
        characterFiveStarsChronological: wishes,
      );

      expect(result.state, RadianceState.normal);
      expect(result.lossStreak, 2);
      expect(result.counter, 2);
    });

    test('Recent 50/50 win resets counter to 0', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 76,
          createdAt: DateTime(2026, 1, 1),
        ),
        Wish(
          id: 'w2',
          accountId: 'acc1',
          time: DateTime(2026, 1, 2),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          result: WishResult.featured,
          pity: 75,
          createdAt: DateTime(2026, 1, 2),
        ),
      ];

      final result = calculator.evaluateRadiance(
        characterFiveStarsChronological: wishes,
      );

      expect(result.state, RadianceState.normal);
      expect(result.lossStreak, 0);
      expect(result.counter, 0);
    });
  });
}
