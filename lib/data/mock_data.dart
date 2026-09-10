import '../domain/models/account.dart';
import '../domain/models/banner_type.dart';
import '../domain/models/wish.dart';
import '../domain/models/planner_target.dart';
import '../domain/models/resource_state.dart';
import '../domain/models/income_source.dart';
import '../domain/models/backup_record.dart';
import '../domain/models/app_settings.dart';

class MockData {
  MockData._();

  static final Account accountAmerica = Account(
    internalId: 'acc_america_main',
    uid: '600123456',
    server: 'America',
    nickname: 'Traveler Lumine',
    label: 'America — Main',
    createdAt: DateTime(2023, 9, 28),
    lastUsedAt: DateTime(2026, 9, 4, 18, 30),
  );

  static final Account accountEurope = Account(
    internalId: 'acc_europe_alt',
    uid: '700987654',
    server: 'Europe',
    nickname: 'Aether Alt',
    label: 'Europe — Alt',
    createdAt: DateTime(2024, 2, 15),
    lastUsedAt: DateTime(2026, 8, 20),
  );

  static final List<Account> initialAccounts = [accountAmerica, accountEurope];

  static const ResourceState initialResources = ResourceState(
    primogems: 12840,
    intertwinedFates: 14,
    acquaintFates: 5,
    starglitter: 38,
    genesisCrystals: 300,
  );

  static final List<PlannerTarget> initialTargets = [
    PlannerTarget(
      id: 'target_1',
      accountId: 'acc_america_main',
      name: 'Columbina',
      canonicalItemId: '10000125',
      itemType: WishItemType.character,
      currentCopies: 0,
      desiredCopies: 1,
      desiredState: 'C0',
      priority: TargetPriority.hardLock,
      availableFrom: DateTime(2026, 9, 4),
      deadline: DateTime(2026, 9, 25),
      estimatedDate: DateTime(2026, 9, 25),
      orderIndex: 0,
      note: 'Hard lock Columbina debut banner',
    ),
    PlannerTarget(
      id: 'target_2',
      accountId: 'acc_america_main',
      name: 'Ineffa Weapon',
      itemType: WishItemType.weapon,
      currentCopies: 0,
      desiredCopies: 1,
      desiredState: 'R1',
      priority: TargetPriority.optional,
      availableFrom: DateTime(2026, 10, 16),
      deadline: DateTime(2026, 11, 5),
      estimatedDate: DateTime(2026, 11, 5),
      orderIndex: 1,
      note: 'Only if Columbina comes early',
    ),
    PlannerTarget(
      id: 'target_3',
      accountId: 'acc_america_main',
      name: 'Flins',
      canonicalItemId: '10000120',
      itemType: WishItemType.character,
      currentCopies: 1,
      desiredCopies: 2,
      desiredState: 'C1',
      priority: TargetPriority.oneShot,
      availableFrom: DateTime(2026, 11, 6),
      deadline: DateTime(2026, 11, 26),
      estimatedDate: DateTime(2026, 11, 26),
      orderIndex: 2,
      note: 'Single 50/50 test',
    ),
  ];

  static final List<IncomeSource> initialIncomeSources = [
    IncomeSource(
      id: 'inc_commissions',
      name: 'Daily Commissions',
      amount: 60,
      frequency: IncomeFrequency.daily,
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 12, 31),
      isEnabled: false,
      category: 'Dailies',
    ),
    IncomeSource(
      id: 'inc_welkin',
      name: 'Blessing of the Welkin Moon',
      amount: 90,
      frequency: IncomeFrequency.daily,
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 11, 15),
      isEnabled: false,
      category: 'Subscription',
    ),
    IncomeSource(
      id: 'inc_events',
      name: 'Version 5.4 Major & Minor Events',
      amount: 2260,
      frequency: IncomeFrequency.perPatch,
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 10, 15),
      isEnabled: false,
      category: 'Events',
    ),
    IncomeSource(
      id: 'inc_abyss',
      name: 'Spiral Abyss (Floors 9-12)',
      amount: 800,
      frequency: IncomeFrequency.perPatch,
      startDate: DateTime(2026, 9, 16),
      endDate: DateTime(2026, 12, 31),
      isEnabled: false,
      category: 'Endgame',
    ),
  ];

  static final List<BackupRecord> initialSnapshots = [
    BackupRecord(
      id: 'snap_1',
      timestamp: DateTime(2026, 9, 4, 18, 31),
      type: BackupType.autoSnapshot,
      accountsCount: 2,
      wishesCount: 2482,
      fileSizeBytes: 248000,
      note: 'Automatic daily safety snapshot',
    ),
    BackupRecord(
      id: 'snap_2',
      timestamp: DateTime(2026, 9, 1, 12, 14),
      type: BackupType.beforeRestore,
      accountsCount: 2,
      wishesCount: 2450,
      fileSizeBytes: 242000,
      note: 'Created before importing UIGF bundle',
    ),
    BackupRecord(
      id: 'snap_3',
      timestamp: DateTime(2026, 8, 29, 23, 2),
      type: BackupType.beforeImport,
      accountsCount: 1,
      wishesCount: 2210,
      fileSizeBytes: 218000,
      note: 'Pre-import snapshot for America (sanitized demo)',
    ),
  ];

  static final AppSettings initialSettings = AppSettings(
    themePreference: AppThemePreference.system,
    language: AppLanguage.english,
    isAutoBackupEnabled: true,
    maxAutomaticSnapshots: 10,
    showRadiancePredictions: true,
    collapseSidebar: false,
  );

  /// Generates the initial wish list matching the master prompt specifications:
  /// Total wishes: 2,482
  /// Recent 5★ timeline:
  /// - Flins, Pity 78, Guaranteed (most recent 5★, used guarantee -> current state: 50/50)
  /// - Keqing, Pity 42, Lost 50/50
  /// - Ineffa, Pity 81, Guaranteed
  /// - Mona, Pity 76, Lost 50/50
  /// And current pending pity: 63
  static List<Wish> generateMockWishes() {
    final List<Wish> wishes = [];
    final now = DateTime(2026, 9, 4, 18, 0);

    // 1. Mona (Lost 50/50 at 76, oldest in 4-pull timeline)
    wishes.add(
      Wish(
        id: 'w_5star_1',
        accountId: 'acc_america_main',
        externalWishId: '1000000000000000001',
        time: now.subtract(const Duration(days: 72)),
        itemName: 'Mona',
        itemId: '10000041',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        bannerName: 'Character Event Wish',
        source: WishSource.uigf,
        pity: 76,
        result: WishResult.offBanner,
        previousFiveStarName: 'Diluc',
        wishesSincePreviousFiveStar: 76,
        createdAt: now.subtract(const Duration(days: 72)),
      ),
    );

    // 2. Ineffa (Guaranteed at 81)
    wishes.add(
      Wish(
        id: 'w_5star_2',
        accountId: 'acc_america_main',
        externalWishId: '1000000000000000002',
        time: now.subtract(const Duration(days: 48)),
        itemName: 'Ineffa',
        itemId: '10000116',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        bannerName: 'Character Event Wish - Ineffa',
        source: WishSource.uigf,
        pity: 81,
        result: WishResult.guaranteed,
        previousFiveStarName: 'Mona',
        wishesSincePreviousFiveStar: 81,
        createdAt: now.subtract(const Duration(days: 48)),
      ),
    );

    // 3. Keqing (Lost 50/50 at 42)
    wishes.add(
      Wish(
        id: 'w_5star_3',
        accountId: 'acc_america_main',
        externalWishId: '1000000000000000003',
        time: now.subtract(const Duration(days: 28)),
        itemName: 'Keqing',
        itemId: '10000042',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        bannerName: 'Character Event Wish',
        source: WishSource.automatic,
        pity: 42,
        result: WishResult.offBanner,
        previousFiveStarName: 'Ineffa',
        wishesSincePreviousFiveStar: 42,
        createdAt: now.subtract(const Duration(days: 28)),
      ),
    );

    // 4. Flins (Guaranteed at 78, most recent 5★)
    wishes.add(
      Wish(
        id: 'w_5star_4',
        accountId: 'acc_america_main',
        externalWishId: '1000000000000000004',
        time: now.subtract(const Duration(days: 4, hours: 2)),
        itemName: 'Flins',
        itemId: '10000120',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        bannerName: 'Character Event Wish - Flins',
        source: WishSource.automatic,
        pity: 78,
        result: WishResult.guaranteed,
        previousFiveStarName: 'Keqing',
        wishesSincePreviousFiveStar: 78,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    );

    // Current unpulled character event wishes building up to current pity 63:
    for (int p = 1; p <= 63; p++) {
      final isFourStar =
          (p == 6 || p == 16 || p == 27 || p == 38 || p == 49 || p == 57);
      wishes.add(
        Wish(
          id: 'w_cur_char_$p',
          accountId: 'acc_america_main',
          externalWishId: '2000000000000000${100 + p}',
          time: now.subtract(Duration(days: 3, minutes: (63 - p) * 12)),
          itemName: isFourStar
              ? (p == 57 ? 'Chevreuse' : (p == 49 ? 'Bennett' : 'Xiangling'))
              : (p % 2 == 0 ? 'Slingshot' : 'Debate Club'),
          itemType: isFourStar ? WishItemType.character : WishItemType.weapon,
          rarity: isFourStar ? 4 : 3,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          bannerName: 'Character Event Wish',
          source: WishSource.automatic,
          pity: p,
          result: WishResult.notApplicable,
          createdAt: now.subtract(Duration(days: 3, minutes: (63 - p) * 12)),
        ),
      );
    }

    // Add representative weapon and standard banner wishes
    for (int w = 1; w <= 42; w++) {
      final isFourStar = (w == 10 || w == 20 || w == 30 || w == 39);
      wishes.add(
        Wish(
          id: 'w_weapon_$w',
          accountId: 'acc_america_main',
          externalWishId: '3000000000000000${100 + w}',
          time: now.subtract(Duration(days: 10, hours: 42 - w)),
          itemName: isFourStar ? 'Favonius Lance' : 'Harbinger of Dawn',
          itemType: WishItemType.weapon,
          rarity: isFourStar ? 4 : 3,
          gachaType: '302',
          bannerType: BannerType.weaponEvent,
          bannerName: 'Epitome Invocation',
          source: WishSource.automatic,
          pity: w,
          result: WishResult.notApplicable,
          createdAt: now.subtract(Duration(days: 10, hours: 42 - w)),
        ),
      );
    }

    // Standard banner wishes
    for (int s = 1; s <= 31; s++) {
      final isFourStar = (s == 10 || s == 24);
      wishes.add(
        Wish(
          id: 'w_standard_$s',
          accountId: 'acc_america_main',
          externalWishId: '4000000000000000${100 + s}',
          time: now.subtract(Duration(days: 15, hours: 31 - s)),
          itemName: isFourStar ? 'The Widsith' : 'Black Tassel',
          itemType: WishItemType.weapon,
          rarity: isFourStar ? 4 : 3,
          gachaType: '200',
          bannerType: BannerType.standard,
          bannerName: 'Wanderlust Invocation',
          source: WishSource.uigf,
          pity: s,
          result: WishResult.notApplicable,
          createdAt: now.subtract(Duration(days: 15, hours: 31 - s)),
        ),
      );
    }

    // Europe account mock wishes (separate account data)
    wishes.add(
      Wish(
        id: 'w_eu_5star_1',
        accountId: 'acc_europe_alt',
        externalWishId: '5000000000000000001',
        time: now.subtract(const Duration(days: 12)),
        itemName: 'Raiden Shogun',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        bannerName: 'Reign of Serenity',
        source: WishSource.automatic,
        pity: 55,
        result: WishResult.featured,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    );

    for (int ep = 1; ep <= 18; ep++) {
      final isFourStar = (ep == 8);
      wishes.add(
        Wish(
          id: 'w_eu_char_$ep',
          accountId: 'acc_europe_alt',
          externalWishId: '5000000000000000${100 + ep}',
          time: now.subtract(Duration(days: 5, hours: 18 - ep)),
          itemName: isFourStar
              ? 'Kujou Sara'
              : 'Thrilling Tales of Dragon Slayers',
          itemType: isFourStar ? WishItemType.character : WishItemType.weapon,
          rarity: isFourStar ? 4 : 3,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          bannerName: 'Reign of Serenity',
          source: WishSource.automatic,
          pity: ep,
          result: WishResult.notApplicable,
          createdAt: now.subtract(Duration(days: 5, hours: 18 - ep)),
        ),
      );
    }

    return wishes;
  }
}
