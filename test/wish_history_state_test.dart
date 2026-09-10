import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/features/wishes/providers/wish_history_provider.dart';

void main() {
  test(
    'clearing the undo backup prevents the same wish being restored twice',
    () {
      final wish = Wish(
        id: 'deleted-wish',
        accountId: 'account',
        time: DateTime.utc(2026, 9, 8),
        itemName: 'Mona',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.manual,
        pity: 1,
        createdAt: DateTime.utc(2026, 9, 8),
      );
      final state = WishHistoryState(
        wishes: const [],
        filters: const WishFilterState(),
        deletedWishBackup: wish,
      );

      final cleared = state.copyWith(clearDeletedWishBackup: true);

      expect(cleared.deletedWishBackup, isNull);
    },
  );
}
