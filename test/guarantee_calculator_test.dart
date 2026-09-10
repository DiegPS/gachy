import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/guarantee_calculator.dart';

void main() {
  group('GuaranteeCalculator Tests', () {
    const calculator = GuaranteeCalculator();

    test('Empty wish history yields GuaranteeState.unknown', () {
      final state = calculator.determineGuaranteeState(
        wishesChronologicalAscending: [],
        bannerType: BannerType.characterEvent,
      );
      expect(state, GuaranteeState.unknown);
    });

    test('History with no 5★ yields GuaranteeState.unknown', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Debate Club',
          itemType: WishItemType.weapon,
          rarity: 3,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      final state = calculator.determineGuaranteeState(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );
      expect(state, GuaranteeState.unknown);
    });

    test(
      'Standard character (Lost 50/50) yields GuaranteeState.guaranteed',
      () {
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

        final state = calculator.determineGuaranteeState(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );
        expect(state, GuaranteeState.guaranteed);
      },
    );

    test('Featured character yields GuaranteeState.notGuaranteed (50/50)', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 80,
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      final state = calculator.determineGuaranteeState(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );
      expect(state, GuaranteeState.notGuaranteed);
    });
  });
}
