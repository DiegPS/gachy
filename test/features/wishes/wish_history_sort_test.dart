import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/database_provider.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/features/wishes/providers/wish_history_provider.dart';

import '../../support/fixture_repository_bundle.dart';

void main() {
  test(
    'sorting materializes every cursor page before reporting a global order',
    () async {
      final repositories = createFixtureRepositoryBundle();
      final base = DateTime.utc(2026, 1, 1);
      await repositories.wishes.insertMany([
        for (var index = 0; index < 250; index++)
          Wish(
            id: 'sort_$index',
            accountId: 'acc_america_main',
            externalWishId: 'sort_external_$index',
            time: base.add(Duration(minutes: index)),
            itemName: 'Item ${(249 - index).toString().padLeft(3, '0')}',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 1,
            createdAt: base,
          ),
      ]);
      final container = ProviderContainer(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(repositories),
        ],
      );
      addTearDown(container.dispose);

      container.read(wishHistoryProvider);
      for (var attempt = 0; attempt < 50; attempt++) {
        if (!container.read(wishHistoryProvider).isLoading) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      final initial = container.read(wishHistoryProvider);
      expect(initial.totalCount, greaterThan(200));
      expect(initial.wishes, hasLength(200));
      expect(initial.hasMore, isTrue);

      await container.read(wishHistoryProvider.notifier).setSorting(1);
      final sorted = container.read(wishHistoryProvider);
      expect(sorted.wishes, hasLength(sorted.totalCount));
      expect(sorted.hasMore, isFalse);
      expect(sorted.selectedIndices, isEmpty);

      final names = sorted.wishes.map((wish) => wish.itemName).toList();
      expect(names, orderedEquals([...names]..sort()));

      final notifier = container.read(wishHistoryProvider.notifier);
      await notifier.setRarityFilter(3);
      await notifier.setSearchQuery('Item ');
      final filtered = container.read(wishHistoryProvider);
      expect(filtered.wishes.length, 250);
      expect(filtered.hasMore, isFalse);
      expect(
        filtered.wishes.map((w) => w.itemName),
        orderedEquals(filtered.wishes.map((w) => w.itemName).toList()..sort()),
      );

      await notifier.setSorting(
        0,
      ); // Ascending dates must include the oldest page.
      expect(container.read(wishHistoryProvider).wishes.first.time, base);
      await notifier.deleteWish(0);
      expect(container.read(wishHistoryProvider).wishes.length, 249);
      expect(
        container.read(wishHistoryProvider).wishes.first.time,
        base.add(const Duration(minutes: 1)),
      );
      await notifier.undoDelete();
      expect(container.read(wishHistoryProvider).wishes.first.time, base);
    },
  );
}
