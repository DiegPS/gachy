import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/wish.dart';
import '../../../domain/models/banner_type.dart';
import '../../../domain/repositories/wish_repository.dart';
import '../../../data/repositories/drift/drift_wish_repository.dart';
import '../../../data/database/database_provider.dart';
import '../../accounts/providers/account_provider.dart';

final wishRepositoryProvider = Provider<WishRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return repositoryOrOverride(
    database: db,
    override: ref.watch(repositoryOverridesProvider)?.wishes,
    persistent: DriftWishRepository.new,
  );
});

/// Streams all wishes for the active account (chronologically sorted)
final allWishesForAccountProvider = StreamProvider<List<Wish>>((ref) {
  final accountId = ref.watch(activeAccountIdProvider);
  final repo = ref.watch(wishRepositoryProvider);
  return repo.watchWishes(accountId);
});

class WishFilterState {
  final BannerType? selectedBanner;
  final int? selectedRarity;
  final String searchQuery;
  final int sortColumnIndex;
  final bool isSortAscending;

  const WishFilterState({
    this.selectedBanner = BannerType.characterEvent,
    this.selectedRarity,
    this.searchQuery = '',
    this.sortColumnIndex = 0,
    this.isSortAscending = false,
  });

  WishFilterState copyWith({
    BannerType? selectedBanner,
    bool clearBanner = false,
    int? selectedRarity,
    bool clearRarity = false,
    String? searchQuery,
    int? sortColumnIndex,
    bool? isSortAscending,
  }) {
    return WishFilterState(
      selectedBanner: clearBanner
          ? null
          : (selectedBanner ?? this.selectedBanner),
      selectedRarity: clearRarity
          ? null
          : (selectedRarity ?? this.selectedRarity),
      searchQuery: searchQuery ?? this.searchQuery,
      sortColumnIndex: sortColumnIndex ?? this.sortColumnIndex,
      isSortAscending: isSortAscending ?? this.isSortAscending,
    );
  }
}

class WishHistoryState {
  final List<Wish> wishes;
  final WishFilterState filters;
  final Set<int> selectedIndices;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int totalCount;
  final String? errorMessage;
  final Wish? deletedWishBackup;
  final List<Wish>? deletedWishListBackup;

  const WishHistoryState({
    required this.wishes,
    required this.filters,
    this.selectedIndices = const {},
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.totalCount = 0,
    this.errorMessage,
    this.deletedWishBackup,
    this.deletedWishListBackup,
  });

  WishHistoryState copyWith({
    List<Wish>? wishes,
    WishFilterState? filters,
    Set<int>? selectedIndices,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? totalCount,
    String? errorMessage,
    bool clearError = false,
    Wish? deletedWishBackup,
    bool clearDeletedWishBackup = false,
    List<Wish>? deletedWishListBackup,
    bool clearDeletedWishListBackup = false,
  }) {
    return WishHistoryState(
      wishes: wishes ?? this.wishes,
      filters: filters ?? this.filters,
      selectedIndices: selectedIndices ?? this.selectedIndices,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      deletedWishBackup: clearDeletedWishBackup
          ? null
          : (deletedWishBackup ?? this.deletedWishBackup),
      deletedWishListBackup: clearDeletedWishListBackup
          ? null
          : (deletedWishListBackup ?? this.deletedWishListBackup),
    );
  }
}

class WishHistoryNotifier extends Notifier<WishHistoryState> {
  static const int _pageSize = 200;
  late WishRepository _repository;
  late String _accountId;
  WishCursor? _nextCursor;
  int _loadGeneration = 0;

  @override
  WishHistoryState build() {
    _repository = ref.watch(wishRepositoryProvider);
    final activeAccount = ref.watch(activeAccountProvider);
    _accountId = activeAccount?.internalId ?? '';

    // Wish History deliberately does not subscribe to the all-wishes stream:
    // doing so would materialize the entire table and defeat cursor paging.
    // Its own mutations reload page one, while imports invalidate this
    // provider after committing their transaction.
    Future.microtask(() {
      if (ref.mounted) loadWishes();
    });

    return WishHistoryState(
      wishes: const [],
      filters: const WishFilterState(),
      isLoading: true,
    );
  }

  Future<void> loadWishes() async {
    final generation = ++_loadGeneration;
    _nextCursor = null;
    if (_accountId.isEmpty) {
      state = state.copyWith(
        wishes: [],
        selectedIndices: {},
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        totalCount: 0,
      );
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await _repository.getWishPage(
        accountId: _accountId,
        bannerType: state.filters.selectedBanner,
        rarityFilter: state.filters.selectedRarity,
        searchQuery: state.filters.searchQuery,
        pageSize: _pageSize,
      );
      if (!ref.mounted || generation != _loadGeneration) return;
      _nextCursor = page.nextCursor;

      final sorted = List<Wish>.from(page.items);
      _sortList(
        sorted,
        state.filters.sortColumnIndex,
        state.filters.isSortAscending,
      );

      state = state.copyWith(
        wishes: sorted,
        selectedIndices: {},
        isLoading: false,
        isLoadingMore: false,
        hasMore: page.nextCursor != null,
        totalCount: page.totalCount,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted || generation != _loadGeneration) return;
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: '$error',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    final cursor = _nextCursor;
    if (cursor == null) return;
    final generation = _loadGeneration;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final page = await _repository.getWishPage(
        accountId: _accountId,
        bannerType: state.filters.selectedBanner,
        rarityFilter: state.filters.selectedRarity,
        searchQuery: state.filters.searchQuery,
        cursor: cursor,
        pageSize: _pageSize,
      );
      if (!ref.mounted || generation != _loadGeneration) return;
      _nextCursor = page.nextCursor;
      final combined = <Wish>[...state.wishes, ...page.items];
      _sortList(
        combined,
        state.filters.sortColumnIndex,
        state.filters.isSortAscending,
      );
      state = state.copyWith(
        wishes: combined,
        selectedIndices: {},
        isLoadingMore: false,
        hasMore: page.nextCursor != null,
        totalCount: page.totalCount,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted || generation != _loadGeneration) return;
      state = state.copyWith(isLoadingMore: false, errorMessage: '$error');
    }
  }

  void setBannerFilter(BannerType? banner) {
    state = state.copyWith(
      filters: state.filters.copyWith(
        selectedBanner: banner,
        clearBanner: banner == null,
      ),
    );
    loadWishes();
  }

  void setRarityFilter(int? rarity) {
    state = state.copyWith(
      filters: state.filters.copyWith(
        selectedRarity: rarity,
        clearRarity: rarity == null,
      ),
    );
    loadWishes();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(filters: state.filters.copyWith(searchQuery: query));
    loadWishes();
  }

  Future<void> setSorting(int columnIndex) async {
    bool ascending = true;
    if (state.filters.sortColumnIndex == columnIndex) {
      ascending = !state.filters.isSortAscending;
    }
    state = state.copyWith(
      filters: state.filters.copyWith(
        sortColumnIndex: columnIndex,
        isSortAscending: ascending,
      ),
      selectedIndices: {},
    );

    // The cursor is chronological. Any user-selected ordering is only truthful
    // when every matching row is present, so materialize the remaining local
    // pages on demand instead of pretending that one 200-row page is global.
    if (state.hasMore) {
      await _loadAllRemainingForSorting();
      return;
    }

    final sorted = List<Wish>.from(state.wishes);
    _sortList(sorted, columnIndex, ascending);
    state = state.copyWith(wishes: sorted);
  }

  Future<void> _loadAllRemainingForSorting() async {
    if (state.isLoading || state.isLoadingMore) return;
    final generation = _loadGeneration;
    var cursor = _nextCursor;
    final combined = List<Wish>.from(state.wishes);
    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      while (cursor != null) {
        final page = await _repository.getWishPage(
          accountId: _accountId,
          bannerType: state.filters.selectedBanner,
          rarityFilter: state.filters.selectedRarity,
          searchQuery: state.filters.searchQuery,
          cursor: cursor,
          pageSize: _pageSize,
        );
        if (!ref.mounted || generation != _loadGeneration) return;
        combined.addAll(page.items);
        cursor = page.nextCursor;
      }

      _nextCursor = null;
      _sortList(
        combined,
        state.filters.sortColumnIndex,
        state.filters.isSortAscending,
      );
      state = state.copyWith(
        wishes: combined,
        selectedIndices: {},
        isLoadingMore: false,
        hasMore: false,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted || generation != _loadGeneration) return;
      state = state.copyWith(isLoadingMore: false, errorMessage: '$error');
    }
  }

  void _sortList(List<Wish> list, int columnIndex, bool ascending) {
    list.sort((a, b) {
      int cmp;
      switch (columnIndex) {
        case 0:
          cmp = a.time.compareTo(b.time);
          break;
        case 1:
          cmp = a.itemName.compareTo(b.itemName);
          break;
        case 2:
          cmp = a.rarity.compareTo(b.rarity);
          break;
        case 3:
          cmp = a.itemType.name.compareTo(b.itemType.name);
          break;
        case 4:
          cmp = a.pity.compareTo(b.pity);
          break;
        case 5:
          cmp = (a.fourStarPity ?? 0).compareTo(b.fourStarPity ?? 0);
          break;
        case 6:
          cmp = a.bannerType.displayName.compareTo(b.bannerType.displayName);
          break;
        default:
          cmp = a.time.compareTo(b.time);
      }
      return ascending ? cmp : -cmp;
    });
  }

  void toggleSelection(int index) {
    final updated = Set<int>.from(state.selectedIndices);
    if (updated.contains(index)) {
      updated.remove(index);
    } else {
      updated.add(index);
    }
    state = state.copyWith(selectedIndices: updated);
  }

  void clearSelection() {
    state = state.copyWith(selectedIndices: {});
  }

  Future<Wish?> deleteWish(int index) async {
    if (index >= 0 && index < state.wishes.length) {
      final target = state.wishes[index];
      await _repository.deleteWish(target.id);
      if (!ref.mounted) return target;
      state = state.copyWith(deletedWishBackup: target);
      await loadWishes();
      return target;
    }
    return null;
  }

  Future<void> undoDelete() async {
    if (state.deletedWishBackup != null) {
      final deletedWish = state.deletedWishBackup!;
      await _repository.insertWish(deletedWish);
      if (!ref.mounted) return;
      state = state.copyWith(clearDeletedWishBackup: true);
      await loadWishes();
    }
  }

  Future<void> addManualWish(Wish wish) async {
    await _repository.insertWish(wish);
    if (!ref.mounted) return;
    await loadWishes();
  }

  Future<void> setRadianceResolution(
    Wish wish,
    RadianceResolution resolution,
  ) async {
    await _repository.updateWish(wish.copyWith(radianceResolution: resolution));
    if (!ref.mounted) return;
    await loadWishes();
  }
}

final wishHistoryProvider =
    NotifierProvider<WishHistoryNotifier, WishHistoryState>(
      WishHistoryNotifier.new,
    );
