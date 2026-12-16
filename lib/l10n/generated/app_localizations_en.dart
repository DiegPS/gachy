// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chooseGame => 'Choose a game';

  @override
  String get chooseGameSubtitle =>
      'Select the client whose gacha history you want to connect.';

  @override
  String get addGameAccount => 'Add game account';

  @override
  String get addGameAccountSubtitle =>
      'Open the selected game\'s history and Gachy will identify its UID.';

  @override
  String get automaticGachaImport => 'Automatic gacha import';

  @override
  String get automaticGachaImportSubtitle =>
      'Read the selected game\'s local history session and synchronize it securely.';

  @override
  String gameInstallationDetected(String game) {
    return '$game installation detected';
  }

  @override
  String searchingGameInstallation(String game) {
    return 'Searching for $game';
  }

  @override
  String historyCacheReady(String history) {
    return '$history cache ready';
  }

  @override
  String historyCacheNotReady(String history) {
    return '$history cache not ready';
  }

  @override
  String prepareGameHistory(String history) {
    return 'Prepare $history';
  }

  @override
  String prepareGameAccountSteps(String game, String history) {
    return '1. Open $game with the account you want to add.\n2. Open $history and wait for it to load.\n3. Return to Gachy and check again.';
  }

  @override
  String prepareGameHistorySteps(String game, String history) {
    return '1. Open $game.\n2. Open $history and wait for it to load.\n3. Return to Gachy and check again.';
  }

  @override
  String get pityForThisPool => 'Pity calculated independently for this pool';

  @override
  String syncFromGame(String game) {
    return 'Sync from $game';
  }

  @override
  String syncFromGameDescription(String history) {
    return 'Read $history from the local game client.';
  }

  @override
  String get appTitle => 'Gachy';

  @override
  String get overview => 'Overview';

  @override
  String get overviewTitle => 'Wish Overview';

  @override
  String get overviewSubtitle =>
      'Real-time pity tracking, pull feasibility and wish history overview';

  @override
  String get wishHistory => 'Wish History';

  @override
  String get pullPlanner => 'Pull Planner';

  @override
  String get plannerTitle => 'Wish & Resource Planner';

  @override
  String get plannerSubtitle =>
      'Sequential multi-banner feasibility with worst-case budgeting and income projections';

  @override
  String get statistics => 'Statistics';

  @override
  String get statisticsTitle => 'Wish Statistics & Analysis';

  @override
  String get statisticsSubtitle =>
      'Empirical pulling analytics based exclusively on your real local wish history';

  @override
  String get dataAndBackup => 'Data & Backup';

  @override
  String get settings => 'Settings';

  @override
  String get expandSidebar => 'Expand sidebar';

  @override
  String get collapseSidebar => 'Collapse sidebar';

  @override
  String get selectAccount => 'Select account';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get searchCommands => 'Search commands';

  @override
  String get importWishes => 'Import wishes';

  @override
  String get navigation => 'Navigation';

  @override
  String get accounts => 'Accounts';

  @override
  String get dataImport => 'Data import';

  @override
  String get safety => 'Safety';

  @override
  String get openPlanner => 'Open Pull Planner';

  @override
  String get openHistory => 'Open Wish History';

  @override
  String get openStatistics => 'Open Statistics & Pity Analysis';

  @override
  String get openBackup => 'Open Data & Backup';

  @override
  String get openSettings => 'Open Application Settings';

  @override
  String get createSnapshot => 'Create point-in-time snapshot';

  @override
  String get typeAction => 'Type an action or search query…';

  @override
  String get noMatchingCommands => 'No matching commands';

  @override
  String get applicationSettings => 'Application Settings';

  @override
  String get settingsSubtitle =>
      'Configure appearance, local storage, imports and verified backups';

  @override
  String get general => 'General';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'Select the active interface language';

  @override
  String get appearance => 'Appearance';

  @override
  String get interfaceTheme => 'Interface theme';

  @override
  String get interfaceThemeSubtitle =>
      'Follow Windows automatically or keep a fixed appearance';

  @override
  String get system => 'System';

  @override
  String get dark => 'Dark';

  @override
  String get light => 'Light';

  @override
  String get compactSidebar => 'Compact sidebar';

  @override
  String get compactSidebarSubtitle =>
      'Collapse navigation to icons and maximize working space';

  @override
  String get dataStorage => 'Data & Storage';

  @override
  String get databaseLocation => 'Local SQLite database location';

  @override
  String get openDirectory => 'Open directory';

  @override
  String get storageFootprint => 'Storage footprint';

  @override
  String get backupPolicies => 'Backup & Safety Policies';

  @override
  String get automaticSnapshots => 'Automatic point-in-time snapshots';

  @override
  String get automaticSnapshotsSubtitle =>
      'Keep the latest verified import today and one recovery point from the previous day or session';

  @override
  String get snapshotRetention => 'Manual snapshot limit';

  @override
  String get snapshotRetentionSubtitle =>
      'Maximum snapshots retained when you create recovery points manually';

  @override
  String get snapshotNow => 'Snapshot now';

  @override
  String get advanced => 'Advanced & Database Maintenance';

  @override
  String get verifyIntegrity => 'Verify integrity';

  @override
  String get vacuumDatabase => 'VACUUM database';

  @override
  String get radianceCalculations => 'Capturing Radiance calculations (5.0+)';

  @override
  String get about => 'About Application';

  @override
  String get wishHistorySubtitle =>
      'Permanent local database with pity recalculation and guarantee validation';

  @override
  String get manualEntry => 'Manual entry';

  @override
  String get allRarities => 'All rarities';

  @override
  String get allWishes => 'All wishes';

  @override
  String get noWishesFound => 'No wishes found';

  @override
  String get historyLoadFailed => 'Could not load wish history';

  @override
  String get retry => 'Retry';

  @override
  String get dateServer => 'Date & Time (Server)';

  @override
  String get itemName => 'Item name';

  @override
  String get rarity => 'Rarity';

  @override
  String get type => 'Type';

  @override
  String get banner => 'Banner';

  @override
  String get resultGuarantee => 'Result / Guarantee';

  @override
  String showingWishes(int loaded, int total) {
    return 'Showing $loaded of $total wishes';
  }

  @override
  String get backupManagement => 'Data & Backup Management';

  @override
  String get backupManagementSubtitle =>
      'Verified SQLite snapshots and UIGF 4.2 data portability';

  @override
  String get cancel => 'Cancel';

  @override
  String get restore => 'Restore';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get serverTime => 'server time';

  @override
  String get checkingCache => 'Checking cache';

  @override
  String get syncingWishes => 'Syncing wishes';

  @override
  String get launchSyncChecking => 'Checking your game history…';

  @override
  String get launchSyncDescription =>
      'Gachy is reading the local game cache and looking for new wishes. Your saved data remains available.';

  @override
  String get globalImportAlreadyRunning =>
      'An import is already running. Gachy allows only one data import at a time.';

  @override
  String get upToDate => 'Up to date';

  @override
  String get openGenshin => 'Open Genshin';

  @override
  String get syncWishes => 'Sync wishes';

  @override
  String get otherUidSynced => 'Other UID synced';

  @override
  String get openHistoryShort => 'Open history';

  @override
  String get offline => 'Offline';

  @override
  String get tryLater => 'Try later';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get backupPendingShort => 'Backup pending';

  @override
  String get backupPendingMessage =>
      'Your wishes were saved correctly. The verified recovery backup is pending and Gachy will retry it automatically.';

  @override
  String get syncCacheMissing =>
      'No Wish History cache was found. Open it once inside Genshin.';

  @override
  String get syncCredentialExpired =>
      'The Genshin session expired. Open Wish History once, then retry.';

  @override
  String get syncCredentialInvalid =>
      'The cached Genshin session is invalid. Open Wish History once, then retry.';

  @override
  String get syncNetworkUnavailable =>
      'No connection to HoYoverse. Your saved history remains available.';

  @override
  String get syncRateLimited =>
      'HoYoverse temporarily limited requests. Wait a moment and retry.';

  @override
  String get syncUnexpected =>
      'Automatic synchronization needs attention. Click to retry.';

  @override
  String syncNewWishes(int count) {
    return '+$count wishes';
  }

  @override
  String syncPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get characterBannerShort => 'Character';

  @override
  String get weaponBannerShort => 'Weapon';

  @override
  String get standardBannerShort => 'Standard';

  @override
  String get chronicledBannerShort => 'Chronicled';

  @override
  String get epitomizedPathConfiguration => 'Epitomized Path Configuration';

  @override
  String get epitomizedPathExplanation =>
      'Genshin weapon banner Fate Points cannot be derived from history alone because they reset each banner and require an in-game target selection.';

  @override
  String get currentFatePoints =>
      'Current Fate Points (5.0+ single-point threshold)';

  @override
  String get fateConfigurationUnavailable =>
      'Could not load the weapon banner for this account. Check the active account and try again.';

  @override
  String get unknownNotConfigured => 'Unknown / Not configured';

  @override
  String get doNotAssumeFatePoints => 'Do not assume 0 or 1 point';

  @override
  String get zeroFatePoints => '0 / 1 Fate Points';

  @override
  String get zeroFatePointsExplanation =>
      'Target weapon chosen; no off-target 5★ obtained yet';

  @override
  String get guaranteedFatePoint => '1 / 1 Fate Points (Guaranteed)';

  @override
  String get guaranteedFatePointExplanation =>
      'The next 5★ weapon is guaranteed to be the selected target';

  @override
  String get saveConfiguration => 'Save configuration';

  @override
  String couldNotSaveFatePoints(String error) {
    return 'Could not save Fate Points: $error';
  }

  @override
  String radianceConfirmedFor(String name) {
    return 'Capturing Radiance confirmed for $name';
  }

  @override
  String normalFiftyFiftyConfirmedFor(String name) {
    return 'Normal 50/50 confirmed for $name';
  }

  @override
  String pullCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pulls',
      one: '1 pull',
    );
    return '$_temp0';
  }

  @override
  String medianPityValue(int count) {
    return 'Median pity: $count';
  }

  @override
  String get noFiveStarPulls => 'No 5★ pulls';

  @override
  String winsAndLosses(int wins, int losses) {
    return '$wins wins / $losses losses';
  }

  @override
  String get totalWishesTracked => 'Total Wishes Tracked';

  @override
  String get acrossAllBannerCategories => 'Across all banner categories';

  @override
  String get averageFiveStarPity => 'Average 5★ Pity';

  @override
  String get fiftyFiftyWinRate => '50/50 Win Rate';

  @override
  String get welcomeToGachy => 'Welcome to Gachy';

  @override
  String get noAccountOnboarding =>
      'No account is configured yet. Add a supported HoYoverse game profile or import existing data to start tracking pulls and pity.';

  @override
  String get importFromLocalGame => 'Import from a local game client';

  @override
  String get importExistingUigf => 'Import a UIGF file';

  @override
  String get onboardingEyebrow => 'YOUR WISH HISTORY, FINALLY CLEAR';

  @override
  String get onboardingTitle => 'Your wish history, made useful.';

  @override
  String get onboardingBody =>
      'Find your Genshin Impact, Honkai: Star Rail, or Zenless Zone Zero history, understand pity and guarantees, and keep older records available locally.';

  @override
  String get onboardingPrivacy =>
      'Stored locally on this device — never uploaded by Gachy';

  @override
  String get onboardingPrimaryAction => 'Find my game history';

  @override
  String get onboardingLocalHint =>
      'Choose your game, then open its pull history once if Gachy cannot find it.';

  @override
  String get onboardingOtherWays => 'Other ways to begin';

  @override
  String get onboardingSyncTitle => 'Sync only what is new';

  @override
  String get onboardingSyncBody =>
      'After the first import, Gachy checks recent pages instead of rebuilding everything.';

  @override
  String get onboardingPityTitle => 'Make pity understandable';

  @override
  String get onboardingPityBody =>
      'See pity, guarantees, 50/50 results and banner history in one coherent view.';

  @override
  String get onboardingArchiveTitle => 'Keep the history you earned';

  @override
  String get onboardingArchiveBody =>
      'Older wishes remain in your local archive even after the game stops displaying them.';

  @override
  String get onboardingFlowSource => 'Wish History';

  @override
  String get onboardingFlowTimeline => 'Timeline';

  @override
  String get onboardingFlowPity => 'Pity';

  @override
  String get onboardingFlowArchive => 'Local backup';

  @override
  String get onboardingIllustrationDescription =>
      'Wish records flowing from local game history into an organized timeline, pity indicator and protected local archive.';

  @override
  String get characterEventWish => 'Character Event Wish';

  @override
  String get sharedCharacterPity =>
      'Shared pity across concurrent character banners';

  @override
  String get partialHistory => 'Partial history';

  @override
  String partialHistoryPity(int count) {
    return 'Imported history has no recorded 5★; true pity is at least $count.';
  }

  @override
  String get radianceUnknown => 'Radiance: Unknown';

  @override
  String get radianceUnknownExplanation =>
      'Capturing Radiance cannot be determined without complete 50/50 history.';

  @override
  String priorLossStreakExplanation(int count) {
    return 'Consecutive 50/50 losses before the next non-guaranteed pull: $count';
  }

  @override
  String lossStreak(int count) {
    return 'Loss streak: $count';
  }

  @override
  String radianceState(String state) {
    return 'Radiance: $state';
  }

  @override
  String radianceStateExplanation(String state) {
    return 'Capturing Radiance state: $state';
  }

  @override
  String pullsToHardPity(int count) {
    return '$count pulls to hard pity';
  }

  @override
  String pullsToSoftPity(int count, int threshold) {
    return '$count pulls to soft pity ($threshold)';
  }

  @override
  String get inSoftPityZone => 'Currently in the Soft Pity zone';

  @override
  String get fourStarPityProgress => '4★ Pity Progress';

  @override
  String fourStarPityPulls(int count) {
    return '$count / 10 pulls';
  }

  @override
  String get wishReserves => 'Wish Reserves';

  @override
  String get editResources => 'Edit resources';

  @override
  String get wishesReady => 'wishes ready';

  @override
  String get primogems => 'Primogems';

  @override
  String get intertwinedFates => 'Intertwined Fates';

  @override
  String get fates => 'Fates';

  @override
  String get masterlessStarglitter => 'Masterless Starglitter';

  @override
  String get genesisCrystals => 'Genesis Crystals';

  @override
  String approxWishes(String count) {
    return '≈ $count wishes';
  }

  @override
  String approxExtraFates(int count) {
    return '≈ $count extra fates';
  }

  @override
  String approxExtraWishes(int count) {
    return '≈ $count extra wishes';
  }

  @override
  String get setPlannerTarget => 'Set a planner target';

  @override
  String get noTargetConfigured => 'No target configured';

  @override
  String get compareReserves => 'Compare these reserves with your next goal';

  @override
  String get setTarget => 'Set target';

  @override
  String get recentFiveStarTimeline => 'Recent 5★ Pull Timeline';

  @override
  String latestFiveStarPulls(int count) {
    return 'Latest $count 5★ pulls';
  }

  @override
  String get noFiveStarWishesForAccount =>
      'No 5★ wishes recorded yet for this account';

  @override
  String pityValue(int count) {
    return 'Pity $count';
  }

  @override
  String fatePointsValue(int current, int maximum) {
    return 'Fate Points $current/$maximum';
  }

  @override
  String get fatePointUnknown => 'Fate Point: Unknown';

  @override
  String get epitomizedPathConfiguredTooltip =>
      'Manually configured Epitomized Path target';

  @override
  String get epitomizedPathUnknownTooltip =>
      'Epitomized Path is not configured. Wish history alone cannot determine Fate Points.';

  @override
  String get permanent => 'Permanent';

  @override
  String pullsLeft(int count) {
    return '$count pulls left';
  }

  @override
  String fourStarPityValue(int count) {
    return '4★ Pity: $count / 10';
  }

  @override
  String softPityValue(int count) {
    return 'Soft pity: $count';
  }

  @override
  String epitomizedPathValue(int current, int maximum) {
    return 'Epitomized Path: $current/$maximum';
  }

  @override
  String get epitomizedPathNotConfigured => 'Epitomized Path: Not configured';

  @override
  String get setCurrentFatePoint => 'Set current Fate Point';

  @override
  String get noPlannerTargetSet => 'No Planner Target Set';

  @override
  String get tapToSetGoal => 'Tap to set your next character or weapon goal';

  @override
  String get nextTargetGoal => 'Next Target Goal';

  @override
  String targetDate(String date) {
    return 'Target: $date';
  }

  @override
  String reservesOutOf(int available, int required) {
    return 'Reserves: $available / $required pulls';
  }

  @override
  String get worstCaseCovered => '100% (Worst case covered)';

  @override
  String towardsWorstCase(int percent) {
    return '$percent% towards worst case';
  }

  @override
  String get priorityHardLock => 'Hard lock';

  @override
  String get priorityFlexible => 'Flexible';

  @override
  String get feasibilitySafe => 'Safe';

  @override
  String get feasibilityRisk => 'At risk';

  @override
  String get feasibilityInsufficient => 'Insufficient';

  @override
  String get feasibilityInvalidChronology => 'Invalid chronology';

  @override
  String get beginnerBannerShort => 'Beginner';

  @override
  String get guaranteed => 'Guaranteed';

  @override
  String get guaranteeUnknown => 'Guarantee: Unknown';

  @override
  String get guaranteedTooltip =>
      'The next 5★ character will be the featured character.';

  @override
  String get fiftyFiftyTooltip =>
      'The next 5★ has the standard 50/50 win chance.';

  @override
  String get guaranteeUnknownTooltip =>
      'The imported history does not contain enough previous wishes to determine this state.';

  @override
  String get capturingRadiance => 'Capturing Radiance';

  @override
  String get capturingRadianceTooltip =>
      'Pink wish animation confirmed by the user';

  @override
  String get possibleRadiance => 'Radiance?';

  @override
  String get possibleRadianceTooltip =>
      'This pull matches a Capturing Radiance pattern. Open it to confirm.';

  @override
  String get wonFiftyFifty => 'Won 50/50';

  @override
  String get lostFiftyFifty => 'Lost 50/50';

  @override
  String get wonSeventyFiveTwentyFive => 'Won 75/25';

  @override
  String get lostSeventyFiveTwentyFive => 'Lost 75/25';

  @override
  String get standard => 'Standard';

  @override
  String get unknown => 'Unknown';

  @override
  String get featuredItem => 'Featured';

  @override
  String get confirmFiftyFiftyOutcome => 'Won the 50/50?';

  @override
  String get confirmSeventyFiveTwentyFiveOutcome => 'Won the 75/25?';

  @override
  String get featuredUnknownAcquisitionTooltip =>
      'Featured item. The imported history does not contain enough earlier wishes to determine whether it was guaranteed or a 50/50 win.';

  @override
  String get featuredUnknownWeaponAcquisitionTooltip =>
      'Featured weapon. Open its details to confirm whether it was guaranteed or a 75/25 win.';

  @override
  String get wonFiftyFiftyTooltip =>
      'Won 50/50: maximum-luck outcome; pity and guarantee were preserved.';

  @override
  String get guaranteedPullTooltip =>
      'Guaranteed pull secured by the previous off-banner result.';

  @override
  String get lostFiftyFiftyTooltip => 'Lost 50/50: the next 5★ is guaranteed.';

  @override
  String get wonSeventyFiveTwentyFiveTooltip =>
      'Won 75/25: obtained a featured weapon without using a guarantee.';

  @override
  String get lostSeventyFiveTwentyFiveTooltip =>
      'Lost 75/25: the next 5★ weapon is guaranteed to be featured.';

  @override
  String get standardWishTooltip =>
      'Standard wish banner; the 50/50 mechanic does not apply.';

  @override
  String get inspectFiveStarDetails => 'Inspect 5★ details';

  @override
  String get copyItemName => 'Copy item name';

  @override
  String copiedItemToClipboard(String name) {
    return 'Copied “$name” to the clipboard';
  }

  @override
  String get deleteRecord => 'Delete record';

  @override
  String wishDeleted(String name) {
    return 'Wish “$name” deleted';
  }

  @override
  String get undo => 'Undo';

  @override
  String get importEllipsis => 'Import…';

  @override
  String get syncFromGenshin => 'Sync from Genshin';

  @override
  String get characterEvent => 'Character Event';

  @override
  String get weaponEvent => 'Weapon Event';

  @override
  String get standardWish => 'Standard Wish';

  @override
  String get beginnerWish => 'Beginner Wish';

  @override
  String get hsrCharacterEvent => 'Character Event Warp';

  @override
  String get hsrLightConeEvent => 'Light Cone Event Warp';

  @override
  String get hsrCollaborationCharacter => 'Character Collaboration Warp';

  @override
  String get hsrCollaborationLightCone => 'Light Cone Collaboration Warp';

  @override
  String get hsrStandard => 'Stellar Warp';

  @override
  String get hsrDeparture => 'Departure Warp';

  @override
  String get zzzExclusive => 'Exclusive Channel';

  @override
  String get zzzWEngine => 'W-Engine Channel';

  @override
  String get zzzStable => 'Stable Channel';

  @override
  String get zzzBangboo => 'Bangboo Channel';

  @override
  String get unknownPool => 'Unknown pool';

  @override
  String get searchWishHistoryHint => 'Search items, weapons or banners…';

  @override
  String get fiveStarOnly => '5★ only';

  @override
  String get fourStarOnly => '4★ only';

  @override
  String get threeStarOnly => '3★ only';

  @override
  String noWishSearchMatches(String query) {
    return 'No records match “$query”. Adjust the filters or search text.';
  }

  @override
  String get noWishesInBanner =>
      'This banner has no wish records yet. Import from Genshin or add one manually.';

  @override
  String get importData => 'Import data';

  @override
  String get fiveStarPity => '5★ Pity';

  @override
  String get fourStarPity => '4★ Pity';

  @override
  String get character => 'Character';

  @override
  String get weapon => 'Weapon';

  @override
  String afterPreviousFiveStar(String name) {
    return 'after $name';
  }

  @override
  String get fiveStarWishInspection => '5★ Wish Inspection';

  @override
  String get chainAndGuaranteeHistory => 'Chain analysis and guarantee history';

  @override
  String get fiveStarRarity => '5★ Rarity';

  @override
  String get obtainedAtPity => 'Obtained at pity';

  @override
  String get pullResult => 'Pull result';

  @override
  String get previousFiveStarInChain => 'Previous 5★ in chain';

  @override
  String get noneRecordedInHistory => 'None recorded in history';

  @override
  String get nextPullGuaranteeState => 'Next-pull guarantee state';

  @override
  String get fiftyFiftyReset => '50/50 (reset)';

  @override
  String get seventyFiveTwentyFiveReset => '75/25 (reset)';

  @override
  String get nextFiveStarGuaranteed => 'Guaranteed (next 5★ is featured)';

  @override
  String get pullTimestamp => 'Pull timestamp';

  @override
  String get importSource => 'Import source';

  @override
  String acquisitionQuestion(String name) {
    return 'Did you already have a guarantee before obtaining $name?';
  }

  @override
  String acquisitionConfirmationSemantics(String name) {
    return 'Previous guarantee confirmation for $name';
  }

  @override
  String get acquisitionEvidenceExplanation =>
      'This is the first visible featured 5★ in the chain. Confirm the earlier guarantee state so Gachy can classify it correctly.';

  @override
  String acquisitionWon(String ratio) {
    return 'No, won $ratio';
  }

  @override
  String acquisitionWonChecked(String ratio) {
    return 'Won $ratio ✓';
  }

  @override
  String get acquisitionGuaranteed => 'Yes, it was guaranteed';

  @override
  String get acquisitionGuaranteedChecked => 'Guaranteed ✓';

  @override
  String crossGameOutcomeQuestion(String name) {
    return 'What happened when you obtained $name?';
  }

  @override
  String get crossGameOutcomeExplanation =>
      'Gachy does not yet have a verified historical featured-item catalog for this game. Your answer lets it calculate the next guarantee without guessing.';

  @override
  String acquisitionLost(String ratio) {
    return 'Lost $ratio (standard item)';
  }

  @override
  String acquisitionLostChecked(String ratio) {
    return 'Lost $ratio ✓';
  }

  @override
  String acquisitionLossSavedFor(String name) {
    return 'Loss recorded for $name';
  }

  @override
  String acquisitionWinSavedFor(String name) {
    return 'Win confirmed for $name';
  }

  @override
  String acquisitionGuaranteeSavedFor(String name) {
    return 'Guaranteed pull confirmed for $name';
  }

  @override
  String radianceQuestion(String name) {
    return 'Did Capturing Radiance trigger for $name?';
  }

  @override
  String pinkAnimationConfirmed(String name) {
    return 'Pink animation confirmed for $name.';
  }

  @override
  String normalGoldConfirmed(String name) {
    return 'Normal gold animation confirmed for $name.';
  }

  @override
  String radianceConfirmationSemantics(String name) {
    return 'Capturing Radiance confirmation for $name';
  }

  @override
  String get radianceEvidenceExplanation =>
      'This pull followed two recorded 50/50 loss cycles. The wish API does not save the animation, so your confirmation is required.';

  @override
  String get pinkAnimationChecked => 'Pink animation ✓';

  @override
  String get yesPinkAnimation => 'Yes, pink animation';

  @override
  String get normalGoldChecked => 'Normal gold ✓';

  @override
  String get noNormalGold => 'No, normal gold';

  @override
  String get sourceAutomatic => 'Automatic sync';

  @override
  String get sourceManual => 'Manual entry';

  @override
  String get sourceImport => 'File import';

  @override
  String get sourcePaimonBackup => 'Paimon.moe import';

  @override
  String get sourceBackupRestore => 'Backup restore';

  @override
  String get manualWishEntry => 'Manual Wish Entry';

  @override
  String get manualWishEntrySubtitle =>
      'Add a missing wish and recalculate its pity chain automatically';

  @override
  String get invalidThreeStarCharacter =>
      'Impossible state: 3★ characters do not exist in Genshin Impact.';

  @override
  String get invalidWeaponOnCharacterBanner =>
      'Impossible state: 5★ weapons cannot be obtained from Character Event banners.';

  @override
  String get invalidCharacterOnWeaponBanner =>
      'Impossible state: 5★ characters cannot be obtained from Weapon Event banners.';

  @override
  String get itemNameHint => 'e.g. Columbina, Mona or Favonius Sword';

  @override
  String get changeDate => 'Change date';

  @override
  String get bannerType => 'Banner type';

  @override
  String rarityValue(int rarity) {
    return '$rarity★ Rarity';
  }

  @override
  String get itemType => 'Item type';

  @override
  String get confirmManualWish =>
      'I confirm this wish is accurate. Adding it will recalculate the pity chain for this banner automatically.';

  @override
  String get addWish => 'Add wish';

  @override
  String get addPlannerTarget => 'Add planner target';

  @override
  String get addPlannerTargetSubtitle =>
      'Specify the character or weapon, ownership and priority strategy';

  @override
  String get targetName => 'Target name';

  @override
  String get targetNameHint => 'e.g. Columbina, Mavuika or Capitano';

  @override
  String get currentOwnership => 'Current ownership';

  @override
  String get targetGoal => 'Target goal';

  @override
  String get copiesNeeded => 'Copies needed';

  @override
  String get unownedCopies => 'Unowned (0 copies)';

  @override
  String copyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copies',
      one: '1 copy',
    );
    return '$_temp0';
  }

  @override
  String copyCountNeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copies needed',
      one: '1 copy needed',
    );
    return '$_temp0';
  }

  @override
  String get priorityStrategy => 'Priority strategy';

  @override
  String get priorityHardLockDescription =>
      'Must be secured before lower-priority targets';

  @override
  String get priorityFlexibleDescription =>
      'May be skipped if reserves become insufficient';

  @override
  String get saveTarget => 'Save target';

  @override
  String get incomeSources => 'Income sources';

  @override
  String get addTarget => 'Add target';

  @override
  String get chronologyCausalityConflict => 'Chronology causality conflict';

  @override
  String get immediateReserves => 'Immediate reserves';

  @override
  String primosAndFates(int primos, int fates) {
    return '$primos primogems + $fates fates';
  }

  @override
  String get projectedFutureIncome => 'Projected future income';

  @override
  String get fromEnabledIncomeSources => 'From enabled dailies and events';

  @override
  String get totalAvailableWishes => 'Total available wishes';

  @override
  String get immediatePlusProjected => 'Immediate + projected';

  @override
  String get worstCaseBudgetNeeded => 'Worst-case budget needed';

  @override
  String get sequentialTargetsQueue => 'Sequential target queue';

  @override
  String get updateResourceReserves => 'Update resource reserves';

  @override
  String get updateResourceReservesSubtitle =>
      'Manually adjust your current in-game currencies';

  @override
  String get primogemsConversionLabel => 'Primogems (160 = 1 wish)';

  @override
  String get acquaintFatesStandard => 'Acquaint Fates (standard)';

  @override
  String get saveReserves => 'Save reserves';

  @override
  String get configurableIncomeSources => 'Configurable income sources';

  @override
  String get configurableIncomeSourcesSubtitle =>
      'Add or edit future income, amounts and dates';

  @override
  String get incomeOptInExplanation =>
      'New sources start disabled. Set their amount and dates, then enable the income you expect to receive.';

  @override
  String primogemsWithFrequency(int amount, String frequency) {
    return '$amount primogems ($frequency)';
  }

  @override
  String get done => 'Done';

  @override
  String get priorityOptional => 'Optional';

  @override
  String get priorityOptionalDescription =>
      'Pull only if later hard-lock targets remain safe';

  @override
  String get priorityOneShot => 'One shot';

  @override
  String get priorityOneShotDescription =>
      'Make one limited 50/50 attempt (one pity cycle)';

  @override
  String pullScenariosFor(String name, String transition) {
    return 'Pull scenarios for $name ($transition)';
  }

  @override
  String cumulativeBudget(int count) {
    return 'Cumulative budget: $count pulls';
  }

  @override
  String get expectedAverage => 'Expected (average)';

  @override
  String get modeledAverage => 'Modeled average (~50%)';

  @override
  String safeProbability(String probability) {
    return 'Safe ($probability)';
  }

  @override
  String get highConfidenceMargin => 'High-confidence margin';

  @override
  String badLuckProbability(String probability) {
    return 'Bad luck ($probability)';
  }

  @override
  String get adverseFiftyFifty => 'Adverse 50/50 and soft pity';

  @override
  String get worstCase => 'Worst case';

  @override
  String get mechanicalGuaranteeCeiling => 'Mechanical guarantee ceiling';

  @override
  String get resourceBannerRoadmap => 'Resource and banner roadmap';

  @override
  String totalProjectedReserves(int count) {
    return 'Total projected reserves: $count wishes';
  }

  @override
  String get today => 'Today';

  @override
  String wishesReadyCount(int count) {
    return '$count wishes ready';
  }

  @override
  String averagePullsShort(int count) {
    return '$count average pulls';
  }

  @override
  String worstAndVerdict(int count, String verdict) {
    return '$count worst case • $verdict';
  }

  @override
  String incomeWishesShort(int count) {
    return '+$count wishes income';
  }

  @override
  String get noFutureIncome => 'No future income';

  @override
  String get projectedBalance => 'Projected balance';

  @override
  String surplusWorstCase(int count) {
    return '+$count surplus (worst case)';
  }

  @override
  String deficitWorstCase(int count) {
    return '$count deficit (worst case)';
  }

  @override
  String worstPulls(int count) {
    return 'Worst: $count pulls';
  }

  @override
  String expectedPulls(int count) {
    return 'Expected: $count pulls';
  }

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get removeTarget => 'Remove target';

  @override
  String get acrossAllBannerHistory => 'Across all banner history';

  @override
  String get medianPity => 'Median pity';

  @override
  String get halfFiveStarsByPoint =>
      'Half of your 5★ pulls arrived by this point';

  @override
  String get overallFourStarRate => 'Overall 4★ rate';

  @override
  String get observedRateAllWishes => 'Observed rate across every tracked wish';

  @override
  String get earliestFiveStarPull => 'Earliest 5★ pull';

  @override
  String get luckiestRecordedArrival => 'Your luckiest recorded arrival';

  @override
  String get latestFiveStarPull => 'Latest 5★ pull';

  @override
  String get longestRecordedWait => 'Your longest recorded wait';

  @override
  String pityCount(int count) {
    return '$count pity';
  }

  @override
  String fiveAndFourStarSummary(int fiveStars, int fourStars) {
    return '$fiveStars 5★ / $fourStars 4★ pulls';
  }

  @override
  String get wishesInLocalHistory => 'wishes in your local history';

  @override
  String get fiveStarPulls => '5★ pulls';

  @override
  String get fourStarPulls => '4★ pulls';

  @override
  String get fiveStarShare => '5★ share';

  @override
  String get fiftyFiftyOutcomeRate => '50/50 outcome rate';

  @override
  String wonAndLost(int wins, int losses) {
    return '$wins won / $losses lost';
  }

  @override
  String get fiftyFiftyWinRateLabel => '50/50 win rate';

  @override
  String get noFiftyFiftyOutcomes => 'No 50/50 outcomes recorded';

  @override
  String wonFiftyFiftyPulls(int count) {
    return 'Won 50/50 ($count pulls)';
  }

  @override
  String lostFiftyFiftyPulls(int count) {
    return 'Lost 50/50 ($count pulls)';
  }

  @override
  String get bannerBreakdownPerformance => 'Banner breakdown and performance';

  @override
  String wishesTrackedCount(int count) {
    return '$count wishes tracked';
  }

  @override
  String fiveStarsCount(int count) {
    return '$count five-stars';
  }

  @override
  String fourStarsCount(int count) {
    return '$count four-stars';
  }

  @override
  String averagePityShort(String value) {
    return '$value average pity';
  }

  @override
  String hardPityValue(int count) {
    return 'Hard pity: $count';
  }

  @override
  String get fiveStarPityDistribution => '5★ pity distribution';

  @override
  String peakPityZone(String range, String percentage) {
    return 'Peak zone: $range pulls ($percentage%)';
  }

  @override
  String get noFiveStarPullsRecorded => 'No 5★ pulls recorded';

  @override
  String distributionTooltip(String range, int count, String percentage) {
    return '$range pulls: $count five-stars ($percentage%)';
  }

  @override
  String get teyvatChronicles => 'Teyvat Chronicles and Curiosities';

  @override
  String get teyvatChroniclesSubtitle =>
      'Anecdotes, luck records, habits and unusual facts derived from your wish history.';

  @override
  String get astralExpressChronicles =>
      'Astral Express Chronicles and Curiosities';

  @override
  String get astralExpressChroniclesSubtitle =>
      'Anecdotes, luck records, habits and unusual facts derived from your warp history.';

  @override
  String get newEriduChronicles => 'New Eridu Chronicles and Curiosities';

  @override
  String get newEriduChroniclesSubtitle =>
      'Anecdotes, luck records, habits and unusual facts derived from your signal search history.';

  @override
  String get tooFewWishes => 'Too few wishes recorded';

  @override
  String get unlockInsightsExplanation =>
      'Import your history or keep gachyng in Teyvat to unlock your destiny profile, personal nemesis and streaks.';

  @override
  String get extremesOfFate => 'Extremes of Fate: Glory vs. Endurance';

  @override
  String get pityRecords => 'Pity records';

  @override
  String get extremesNeedTwo =>
      'At least two 5★ pulls are required to compare your extremes of luck and endurance.';

  @override
  String get luckiestPull => 'The luckiest';

  @override
  String get maximumFortune => 'Maximum fortune';

  @override
  String get hardestPull => 'The most resilient';

  @override
  String get testOfPatience => 'Test of patience';

  @override
  String primogemCost(String count) {
    return '($count primogems)';
  }

  @override
  String get destinyProfile => 'Destiny profile';

  @override
  String get noviceExplorerTitle => '✦ Novice Explorer ✦';

  @override
  String get noviceExplorerSubtitle =>
      'Your stars are only beginning to align in Teyvat\'s sky.';

  @override
  String get noviceExplorerNeutralSubtitle =>
      'Your journey is just beginning and your luck profile is still taking shape.';

  @override
  String get celestiaChosenTitle => '✦ Chosen by Celestia ✦';

  @override
  String get celestiaChosenSubtitle =>
      'The Archons smile on your wishes. Your 50/50 rate and average pity defy the odds.';

  @override
  String get honoraryBennettTitle => '✦ Honorary Child of Bennett ✦';

  @override
  String get honoraryBennettSubtitle =>
      'Your luck is legendary for the wrong reasons, but every victory becomes a feat worth celebrating.';

  @override
  String get fortunesFavoriteTitle => '✦ Fortune\'s Favorite ✦';

  @override
  String get fortunesFavoriteSubtitle =>
      'Your win rate and average pity defy the odds.';

  @override
  String get unshakenSpiritTitle => '✦ Unshaken Spirit ✦';

  @override
  String get unshakenSpiritSubtitle =>
      'Luck has tested you, but every victory is still worth celebrating.';

  @override
  String get earlyPityMasterTitle => '✦ Early-Pity Master ✦';

  @override
  String get earlyPityMasterSubtitle =>
      'At least a third of your 5★ pulls arrived before soft pity. Fate bends toward you.';

  @override
  String get hardPityVipTitle => '✦ Hard-Pity VIP ✦';

  @override
  String get hardPityVipSubtitle =>
      'You have stared into the abyss of 84+ pulls. Morax\'s unwavering patience lives in your account.';

  @override
  String get hardPityNeutralSubtitle =>
      'You have endured 84+ pulls. Your patience is remarkable.';

  @override
  String get destinyTravelerTitle => '✦ Traveler of Destiny ✦';

  @override
  String get destinyTravelerSubtitle =>
      'Your numbers reflect Teyvat\'s true balance: patience, perseverance and moments of glory.';

  @override
  String get fortuneVoyagerTitle => '✦ Voyager of Fortune ✦';

  @override
  String get fortuneVoyagerSubtitle =>
      'Your numbers reflect a true balance of patience, perseverance and moments of glory.';

  @override
  String get longestFiftyFiftyStreak => 'Longest 50/50 streak';

  @override
  String victoryCount(int count) {
    return '+$count victories';
  }

  @override
  String get noStreak => 'No streak';

  @override
  String get earlyPullRate => 'Early-pull rate (before soft pity)';

  @override
  String percentageAndPulls(num percentage, int count) {
    return '$percentage% ($count pulls)';
  }

  @override
  String get activeStreak => 'Active streak';

  @override
  String consecutiveWins(int count) {
    return '+$count consecutive wins';
  }

  @override
  String consecutiveLosses(int count) {
    return '$count consecutive losses';
  }

  @override
  String get inProgress => 'In progress';

  @override
  String get yourFiftyFiftyNemesis => 'Your 50/50 Nemesis';

  @override
  String get fiveStarSpook => '5★ spook';

  @override
  String nemesisLosses(int count, num percentage) {
    return 'They ruined $count of your 50/50 pulls ($percentage% of all losses).';
  }

  @override
  String get noNemesis => 'No nemesis!';

  @override
  String get noNemesisExplanation =>
      'You have no recorded 50/50 losses. The Archons are on your side.';

  @override
  String get unofficialC20 => 'Your Unofficial C20';

  @override
  String get fourStarTop => 'Top 4★';

  @override
  String repeatedCharacterOverflow(int count, int overflow) {
    return 'Obtained $count times (+$overflow copies above C6 converted into Starglitter).';
  }

  @override
  String repeatedCharacterCount(int count) {
    return 'Obtained $count times in your wish history.';
  }

  @override
  String get notCrownedYet => 'Not crowned yet';

  @override
  String get notEnoughFourStarCharacters =>
      'There are not enough 4★ records to determine your most loyal companion.';

  @override
  String get recyclingKing => 'King of Recycling';

  @override
  String get threeStarLeader => '3★ leader';

  @override
  String threeStarRefinements(int count, int refinements) {
    return 'You obtained $count copies—enough to refine an R5 weapon $refinements times and equip an army!';
  }

  @override
  String get pristineInventory => 'Pristine inventory';

  @override
  String get noThreeStarWeapons => 'No 3★ weapons have been recorded yet.';

  @override
  String get faithfulAlly => 'Your Faithful Ally';

  @override
  String get fourStarWeapon => '4★ weapon';

  @override
  String fourStarWeaponRefinements(int count, int refinements) {
    return 'Obtained $count times—enough for guaranteed R5 refinement $refinements times!';
  }

  @override
  String fourStarWeaponProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return 'Obtained $_temp0. On the way to your first R5.';
  }

  @override
  String get notForgedYet => 'Not forged yet';

  @override
  String get notEnoughFourStarWeapons =>
      'There are not enough 4★ weapon records.';

  @override
  String get sacredHour => 'Your Sacred Hour';

  @override
  String get mysticHabits => 'Mystic habits';

  @override
  String get hourSlotNoData => 'No data';

  @override
  String get hourSlotOvernight => 'Overnight (00:00–06:00)';

  @override
  String get hourSlotMorning => 'Morning (06:00–12:00)';

  @override
  String get hourSlotAfternoon => 'Afternoon (12:00–18:00)';

  @override
  String get hourSlotEvening => 'Evening (18:00–24:00)';

  @override
  String get weekdayUnknown => 'No data';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String mysticHabitSummary(num percentage, String weekday) {
    return '$percentage% of your 5★ pulls arrived during this period. Your most generous day is $weekday.';
  }

  @override
  String get floodDay => 'The Flood Day';

  @override
  String get recordSession => 'Record session';

  @override
  String floodDaySummary(int count) {
    return 'Your most intense session: $count wishes in a single day.';
  }

  @override
  String get noMassiveSession => 'No massive session';

  @override
  String get noGroupedWishes =>
      'There are not enough wishes grouped into one day yet.';

  @override
  String get teyvatWallet => 'Teyvat Wallet';

  @override
  String get astralExpressWallet => 'Astral Express Wallet';

  @override
  String get newEriduWallet => 'New Eridu Wallet';

  @override
  String get realEconomy => 'Real economy';

  @override
  String get primogemName => 'primogems';

  @override
  String get stellarJadeName => 'Stellar Jade';

  @override
  String get polychromeName => 'Polychrome';

  @override
  String get welkinMoonName => 'Welkin Moons';

  @override
  String get expressSupplyPassName => 'Express Supply Passes';

  @override
  String get interKnotMembershipName => 'Inter-Knot Memberships';

  @override
  String gameCurrencyTotal(String count, String currency) {
    return '$count $currency';
  }

  @override
  String economyWithMonthlyPass(
    int passes,
    String passName,
    String cost,
    String currency,
    num pulls,
  ) {
    return 'Equivalent to $passes $passName. Your real cost per promotional 5★ is about $cost $currency ($pulls pulls).';
  }

  @override
  String economyWithoutMonthlyPass(int passes, String passName) {
    return 'Equivalent to $passes $passName invested in pulls.';
  }

  @override
  String primogemsTotal(String count) {
    return '$count primogems';
  }

  @override
  String economyWithPromotional(int welkins, String cost, num pulls) {
    return 'Equivalent to $welkins Welkin Moons. Your real cost per promotional 5★ is about $cost primogems ($pulls wishes).';
  }

  @override
  String economyWithoutPromotional(int welkins) {
    return 'Equivalent to $welkins Welkin Moons invested in wishes.';
  }

  @override
  String get chooseImportSource =>
      'Choose where your Gachy data should come from';

  @override
  String get syncFromGenshinDescription =>
      'Read Wish History from the active game client cache. Nothing is uploaded.';

  @override
  String get recommended => 'Recommended';

  @override
  String get importUigfFile => 'Import UIGF File';

  @override
  String get importUigfDescription =>
      'Merge wishes from a compatible UIGF 4.2 JSON file after reviewing its contents.';

  @override
  String get restoreFullArchive => 'Restore Full Archive';

  @override
  String get restoreFullArchiveDescription =>
      'Replace all local accounts, wishes, planner data and settings from a Gachy archive.';

  @override
  String get switchGenshinAccount => 'Switch Genshin account';

  @override
  String get manageLocalProfiles =>
      'Manage local profiles and switch active account data';

  @override
  String get deleteAccountQuestion => 'Delete account?';

  @override
  String get deleteAccountSubtitle =>
      'Permanently remove this profile and all of its local data';

  @override
  String deleteAccountWarning(String label, String uid) {
    return 'This permanently removes locally stored wish history, planner targets, resources and import history for “$label” (UID $uid).';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get serverAmerica => 'America (UID 6xx)';

  @override
  String get serverEurope => 'Europe (UID 7xx)';

  @override
  String get serverAsia => 'Asia (UID 8xx)';

  @override
  String get serverTwHkMo => 'TW/HK/MO (UID 9xx)';

  @override
  String get serverChinaOfficial => 'Mainland China · Official (UID 1xx/2xx)';

  @override
  String get serverChinaChannel => 'Mainland China · Channel (UID 5xx)';

  @override
  String get addNewAccountProfile => 'Add new account profile';

  @override
  String get addAccountFromGenshin => 'Add a Genshin account';

  @override
  String get addAccountFromGenshinSubtitle =>
      'Gachy detects the UID and server from the newest Wish History session';

  @override
  String get prepareNewAccount => 'Prepare the account you want to add';

  @override
  String get prepareNewAccountSteps =>
      '1. Open Genshin Impact with the other account.\n2. Open Wishes.\n3. Open Wish History and wait until it loads.\n4. Return here and let Gachy detect, add and synchronize it.';

  @override
  String get detectAndAddAccount => 'Detect and add account';

  @override
  String get accountIdentityUnavailable =>
      'Gachy could not identify a UID in the newest Wish History session. Open the other account’s Wish History, make sure it contains at least one wish, then try again.';

  @override
  String get selectedAccountUnavailable =>
      'The newest Wish History belongs to another account. Use Add account to import it, or reopen Wish History on the selected account.';

  @override
  String accountAddedAndSelected(String uid) {
    return 'UID $uid is ready and selected';
  }

  @override
  String get deleteProfile => 'Delete profile';

  @override
  String accountUidAndServer(String uid, String server) {
    return 'UID: $uid • $server';
  }

  @override
  String get createManualSnapshot => 'Create manual snapshot';

  @override
  String get createManualSnapshotSubtitle =>
      'Save a verified point-in-time copy of your local database';

  @override
  String get snapshotDescription => 'Snapshot description or note';

  @override
  String get snapshotDescriptionHint => 'e.g. Before a pulling session';

  @override
  String get snapshotCreatedVerified => 'Local snapshot created and verified';

  @override
  String snapshotFailed(String error) {
    return 'Snapshot failed: $error';
  }

  @override
  String get noAccountAvailableToExport => 'No account is available to export.';

  @override
  String uigfExported(String path, int count) {
    return 'UIGF 4.2 exported to $path ($count wishes)';
  }

  @override
  String uigfExportFailed(String error) {
    return 'UIGF export failed: $error';
  }

  @override
  String fullArchiveExported(String path) {
    return 'Full archive exported and verified at $path';
  }

  @override
  String archiveExportFailed(String error) {
    return 'Archive export failed: $error';
  }

  @override
  String get snapshotRestored => 'Database restored from the snapshot';

  @override
  String get snapshotRemoved => 'Snapshot file removed';

  @override
  String snapshotRemoveFailed(String error) {
    return 'Could not remove snapshot: $error';
  }

  @override
  String get standardFormatsAndUigf => 'Standard formats and UIGF transfer';

  @override
  String get uigfStandard => 'UIGF v4.2 standard';

  @override
  String get uigfTransferDescription =>
      'Interoperable wish migration using Uniformed Interchangeable GachaLog Format v4.2 • uigf.org';

  @override
  String get openUigfStandard => 'Open the UIGF 4.2 specification';

  @override
  String get couldNotOpenUigfStandard =>
      'Could not open the UIGF specification.';

  @override
  String get exportUigf => 'Export UIGF 4.2';

  @override
  String get wishTrackerFullArchive => 'Gachy full companion archive (.json)';

  @override
  String get fullArchiveContents =>
      'Includes wishes, account profiles, planner targets and local settings';

  @override
  String get exportFullArchive => 'Export full archive';

  @override
  String get localSqliteSnapshots => 'Local SQLite snapshots';

  @override
  String get localSnapshotsDescription =>
      'Latest verified daily import, previous daily/session baseline, and snapshots you create manually';

  @override
  String get deleteSnapshot => 'Delete snapshot';

  @override
  String get automaticSafetyCopy => 'Automatic safety copy';

  @override
  String snapshotSummary(String note, int wishes, int accounts, String size) {
    return '$note • $wishes wishes across $accounts profiles ($size)';
  }

  @override
  String get backupTypeAutomatic => 'Automatic snapshot';

  @override
  String get backupTypeBeforeImport => 'Pre-import snapshot';

  @override
  String get backupTypeAfterImport => 'Confirmed post-import backup';

  @override
  String get backupTypeBeforeRestore => 'Pre-restore safety copy';

  @override
  String get backupTypeManual => 'Manual local backup';

  @override
  String get backupTypeCloud => 'Cloud backup';

  @override
  String get sqliteDatabaseEngine => 'SQLite database engine';

  @override
  String get sqliteTruthSource =>
      'Local source of truth with integrity checks and WAL journal';

  @override
  String get databaseHealthy => 'Healthy';

  @override
  String get databaseChecking => 'Checking';

  @override
  String get databaseUnavailable => 'Unavailable';

  @override
  String get databaseMetric => 'Database';

  @override
  String get accountsMetric => 'Accounts';

  @override
  String get totalWishesMetric => 'Total wishes';

  @override
  String get databaseHealthReadFailed =>
      'Could not read database health metrics';

  @override
  String get uigfImportPreview => 'Import Preview (UIGF 4.2)';

  @override
  String get reviewIncomingWishes =>
      'Review incoming wishes before merging them into the local database';

  @override
  String accountInFile(String uid) {
    return 'Account in file: UID $uid';
  }

  @override
  String accountsFoundChoose(int count) {
    return '$count accounts found — choose which ones to merge';
  }

  @override
  String get totalRecordsInFile => 'Total records detected in file';

  @override
  String get newWishesToImport => 'New unrecorded wishes to import';

  @override
  String get duplicatesInDatabase => 'Exact duplicates already in database';

  @override
  String get potentialConflicts => 'Potential content conflicts';

  @override
  String get nothingNewToImport => 'Nothing new to import';

  @override
  String get selectAnAccount => 'Select an account';

  @override
  String mergeWishes(int count) {
    return 'Merge $count Wishes';
  }

  @override
  String get mergeSelectedAccounts => 'Merge Selected Accounts';

  @override
  String databaseDirectoryMessage(String path) {
    return 'Database folder: $path';
  }

  @override
  String get storageFootprintDescription =>
      'Combined size of the database, WAL journal and shared-memory file';

  @override
  String get calculating => 'Calculating…';

  @override
  String get purgeTemporaryCache => 'Clear image cache';

  @override
  String get purgeTemporaryCacheDescription =>
      'Delete downloaded character and weapon artwork. Images are downloaded again when needed.';

  @override
  String get purgeCache => 'Clear cache';

  @override
  String get imageCacheRemoved => 'Downloaded image cache removed';

  @override
  String get visualAssetIndex => 'Visual asset index';

  @override
  String get visualIndexWaiting => 'Waiting for the first automatic update';

  @override
  String visualIndexUpdated(int count, String date) {
    return '$count indexed items • updated $date';
  }

  @override
  String get updating => 'Updating…';

  @override
  String get updateNow => 'Update now';

  @override
  String copiesRetained(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copies',
      one: '1 copy',
    );
    return '$_temp0';
  }

  @override
  String get unlimitedSnapshots => 'Unlimited';

  @override
  String get manualSnapshotTrigger => 'Manual recovery point';

  @override
  String get manualSnapshotTriggerDescription =>
      'Create an immediate verified snapshot of the complete local database';

  @override
  String get settingsSnapshotNote => 'Snapshot from Settings';

  @override
  String get manualSnapshotCreated =>
      'Manual recovery point created and verified';

  @override
  String get sqliteIntegrityCheck => 'SQLite integrity check';

  @override
  String get sqliteIntegrityDescription =>
      'Verify every table and index for database corruption';

  @override
  String get databaseNotAvailable => 'The local database is not available.';

  @override
  String integrityUnexpectedStatus(String status) {
    return 'Integrity check returned $status';
  }

  @override
  String databaseIntegrityVerified(String status) {
    return 'Database integrity verified: $status';
  }

  @override
  String integrityCheckFailed(String error) {
    return 'Integrity check failed: $error';
  }

  @override
  String get vacuumDatabaseTitle => 'Compact SQLite database';

  @override
  String get vacuumDatabaseDescription =>
      'Reclaim unused pages and compact local storage';

  @override
  String get databaseCompacted => 'SQLite database compacted successfully';

  @override
  String databaseCompactionFailed(String error) {
    return 'Database compaction failed: $error';
  }

  @override
  String get radianceCalculationsDescription =>
      'Show evidence-aware Capturing Radiance estimates and confirmation prompts';

  @override
  String appVersionLabel(String subtitle, String version) {
    return '$subtitle • Version $version';
  }

  @override
  String get genshinDesktopCompanion => 'HoYoverse gacha history companion';

  @override
  String get desktopPackage => 'Windows desktop / MSIX';

  @override
  String get licenseAndOpenSource => 'License and open source';

  @override
  String get licenseDescription =>
      'MIT License • no proprietary analytics SDKs';

  @override
  String get licenseLegalese =>
      'Unofficial companion for Genshin Impact, Honkai: Star Rail, and Zenless Zone Zero. Not affiliated with or endorsed by HoYoverse.';

  @override
  String get mitLicense => 'MIT License';

  @override
  String get localFirstPrivacy => 'Local-first privacy';

  @override
  String get privacyPromise =>
      'Gachy never stores or logs your HoYoverse authentication key. It is used only during import and discarded immediately afterward.';

  @override
  String get privacyArchitecture =>
      'Your account. Your data. Your computer. No custom backend or remote Gachy account; your local SQLite database is the source of truth.';

  @override
  String get systemLanguage => 'Use Windows language';

  @override
  String get englishLanguage => 'English';

  @override
  String get spanishLanguage => 'Spanish';

  @override
  String get automaticWishImport => 'Automatic Wish History import';

  @override
  String get automaticWishImportSubtitle =>
      'Private local extraction from the active Genshin client cache';

  @override
  String get gameClientDetection => 'Game client detection';

  @override
  String get genshinInstallationDetected =>
      'Genshin Impact installation detected';

  @override
  String get searchingGenshinInstallation =>
      'Searching for a Genshin Impact installation…';

  @override
  String gameRunning(String process) {
    return 'Game running ($process)';
  }

  @override
  String get gameNotRunningCacheWorks =>
      'Game is closed; a valid saved cache can still be synchronized';

  @override
  String get wishCacheReady => 'Wish History cache is ready';

  @override
  String get wishCacheNotReady => 'Wish History cache is not ready';

  @override
  String get prepareWishHistory => 'Refresh the Wish History cache';

  @override
  String get prepareWishHistorySteps =>
      '1. Start Genshin Impact.\n2. Open the Wish menu with F3.\n3. Open History in the lower-left corner.\n4. Return here and select Check again.';

  @override
  String get checkAgain => 'Check again';

  @override
  String get importInProgress => 'Import in progress';

  @override
  String get importingWishes => 'Importing wishes from HoYoverse…';

  @override
  String get progressReadingCache =>
      'Reading the local cache and validating the saved session…';

  @override
  String get progressConnecting => 'Connecting securely to HoYoverse…';

  @override
  String progressDownloading(String banner, int pages, int items) {
    return 'Synchronizing $banner: $pages pages checked, $items wishes found';
  }

  @override
  String get progressSaving =>
      'Deduplicating and committing verified wishes to the local database…';

  @override
  String get progressBackingUp =>
      'Verifying the database and creating the recovery snapshot…';

  @override
  String get progressCompleted => 'Synchronization completed and saved locally';

  @override
  String get progressGeneric => 'Synchronizing wish history…';

  @override
  String itemsFound(int count) {
    return '$count found';
  }

  @override
  String get stepReadCache => 'Read local cache and session';

  @override
  String get stepConnect => 'Connect to HoYoverse';

  @override
  String get stepDownload => 'Download only the required history pages';

  @override
  String get stepSave => 'Deduplicate and save to SQLite';

  @override
  String get doNotCloseApplication =>
      'Keep Gachy open until synchronization finishes';

  @override
  String get cancelImport => 'Cancel import';

  @override
  String get importCompleted => 'Import completed successfully';

  @override
  String targetAccountSummary(String uid, String server) {
    return 'Target account: UID $uid ($server)';
  }

  @override
  String get pityUpdatedAuthDiscarded =>
      'Pity calculations updated; the temporary authentication reference was discarded';

  @override
  String get targetAccount => 'Target account';

  @override
  String wishesValue(int count) {
    return '$count wishes';
  }

  @override
  String newWishesValue(int count) {
    return '+$count new';
  }

  @override
  String duplicatesValue(int count) {
    return '$count duplicates';
  }

  @override
  String pagesValue(int count) {
    return '$count pages';
  }

  @override
  String get totalRecordsScanned => 'Total records scanned';

  @override
  String get newUnrecordedWishes => 'New unrecorded wishes';

  @override
  String get alreadyInLocalDatabase => 'Already in the local database';

  @override
  String get remotePagesRequested => 'Remote pages requested';

  @override
  String get fastIncrementalBanners => 'Banners synchronized incrementally';

  @override
  String get olderWishesPreserved => 'Older wishes preserved locally';

  @override
  String get historicalGapsNeedRepair =>
      'Historical gaps needing a backup import';

  @override
  String get dataConflictsDetected => 'Data conflicts detected';

  @override
  String conflictsValue(int count) {
    return '$count conflicts';
  }

  @override
  String get authkeyDiscardedExplanation =>
      'The authkey was used only for this import. It was never persisted or logged and its reference has been discarded.';

  @override
  String get viewInHistory => 'View in History';

  @override
  String get importFailed => 'Import failed';

  @override
  String get genericImportError => 'An error occurred during import.';

  @override
  String get hideDetails => 'Hide details';

  @override
  String get technicalDetails => 'Technical details';

  @override
  String get tryAgain => 'Try again';

  @override
  String get gameStatusCheckFailed =>
      'Could not check the Genshin client status.';

  @override
  String get expiredWishLink =>
      'The saved Wish History session expired. Open Wish History once inside Genshin, then try again.';

  @override
  String get invalidWishLink =>
      'The saved Wish History session is invalid. Open Wish History once inside Genshin, then try again.';

  @override
  String get wishCacheNotFoundError =>
      'No Genshin Wish History cache was found. Open the Wish menu with F3, open History, then try again.';

  @override
  String get hoyoverseRateLimited =>
      'HoYoverse temporarily limited requests. Wait a moment and try again.';

  @override
  String get localDatabaseUnavailable => 'The local database is unavailable.';

  @override
  String get invalidUigfDocument =>
      'The file is not a valid UIGF 4.2 document.';

  @override
  String uigfValidationIssue(String code, String path) {
    return 'UIGF validation error $code at $path';
  }

  @override
  String get importOperationFailed => 'The import could not be completed.';

  @override
  String uigfImportSummary(int inserted, int duplicates, int conflicts) {
    return 'Imported $inserted wishes; $duplicates duplicates and $conflicts conflicts';
  }

  @override
  String uigfImportFailed(String error) {
    return 'UIGF import failed: $error';
  }

  @override
  String couldNotImportUigf(String error) {
    return 'Could not import the UIGF file: $error';
  }

  @override
  String get fullRestoreReplacesData =>
      'This replaces local accounts, wishes, resources, planner data and settings.';

  @override
  String get invalidArchive =>
      'The archive is invalid or incompatible with this version of Gachy.';

  @override
  String get fullArchiveRestored => 'Full archive restored successfully';

  @override
  String archiveRestoreFailed(String error) {
    return 'Archive restore failed: $error';
  }

  @override
  String restoreSafetyExplanation(String filename) {
    return 'A verified safety snapshot will be created before restoring “$filename”. Keep Gachy open until restoration finishes.';
  }

  @override
  String get restoringArchive => 'Restoring archive';

  @override
  String get restoreArchive => 'Restore archive';

  @override
  String get databaseInitializationFailed => 'Database initialization failed';

  @override
  String get databaseOpenFailed => 'Gachy could not open its local storage.';

  @override
  String get databaseDataSafeExplanation =>
      'Your local history and files were not deleted. File permissions, low disk space or another process using the database may be responsible.';

  @override
  String get openDataFolder => 'Open data folder';

  @override
  String get retryDatabase => 'Try again';

  @override
  String get openedSnapshotManager =>
      'Opened the recovery-point manager in Data & Backup';

  @override
  String get openedExportManager => 'Opened Data & Backup for export';

  @override
  String historyGapsToast(int count) {
    return '$count historical wishes are missing locally and no longer available remotely. Import a backup to repair them.';
  }

  @override
  String newWishesImportedToast(int count) {
    return '$count new wishes imported into the local database';
  }

  @override
  String get wishesUpToDateToast =>
      'Wish History is up to date in the local database';

  @override
  String get closeWithEscape => 'Close (Esc)';

  @override
  String get unowned => 'Unowned';

  @override
  String copyTransition(String current, String desired, String copies) {
    return '$current → $desired ($copies)';
  }

  @override
  String get plannerSafeTitle => 'Protected in the modeled worst case';

  @override
  String get plannerSafeDescription =>
      'The configured reserves and enabled income sources cover this target without endangering earlier hard locks.';

  @override
  String get plannerRiskTitle => 'Covered only in favorable scenarios';

  @override
  String plannerRiskDescription(int count) {
    return 'The expected scenario fits, but the modeled worst case is short by $count wishes.';
  }

  @override
  String get plannerOneShotTitle => 'One limited 50/50 attempt';

  @override
  String plannerOneShotDescription(int count) {
    return 'Spending is capped at $count wishes so later hard-lock targets remain protected.';
  }

  @override
  String get plannerInsufficientTitle => 'Insufficient budget';

  @override
  String plannerInsufficientDescription(int worst, int expected) {
    return 'The plan is short by $worst wishes for the worst case and $expected for the expected scenario.';
  }

  @override
  String get plannerInvalidTitle => 'Invalid target chronology';

  @override
  String get plannerInvalidDescription =>
      'A target has expired or the dates conflict with the queue order. Edit the dates or reorder the targets.';

  @override
  String get plannerNoTargets => 'No targets in the queue';

  @override
  String get plannerQueueSafe =>
      'The entire queue is protected in the modeled worst case';

  @override
  String get plannerQueueExpected =>
      'The queue fits the expected scenario but remains exposed to bad luck';

  @override
  String get plannerQueueInsufficient =>
      'The available budget does not cover the complete queue';

  @override
  String get incomeFrequencyDaily => 'Daily';

  @override
  String get incomeFrequencyPatch => 'Per 6-week version';

  @override
  String get incomeFrequencyOneTime => 'One-time';

  @override
  String get incomeConfidenceManual => 'Fixed / manual';

  @override
  String get incomeConfidenceRecurring => 'User-enabled recurring';

  @override
  String get incomeConfidenceEstimated => 'Estimate';

  @override
  String accountSwitchTooltip(String name, String uid, String server) {
    return '$name\nUID: $uid ($server)\nSelect to switch account';
  }

  @override
  String timelineWishTooltip(
    String name,
    String banner,
    String date,
    int pity,
    String outcome,
  ) {
    return '$name\nBanner: $banner\nDate: $date\nPity: $pity\nOutcome: $outcome';
  }

  @override
  String get editTarget => 'Edit target';

  @override
  String get editIncome => 'Edit income source';

  @override
  String get addIncome => 'Add income source';

  @override
  String get incomeName => 'Income name';

  @override
  String get incomeAmount => 'Primogems per payment';

  @override
  String get incomeFrequency => 'Frequency';

  @override
  String get incomeEnabled => 'Include in projections';

  @override
  String get incomeEmpty =>
      'No income sources yet. Add a source or start from a template.';

  @override
  String get incomeTemplate => 'Start from a template';

  @override
  String get incomeDailyTemplate => 'Daily commissions';

  @override
  String get incomeSubscriptionTemplate => 'Daily subscription income';

  @override
  String get incomeEventTemplate => 'One-time event reward';

  @override
  String get incomeCustomTemplate => 'Custom source';

  @override
  String get incomeTimingExplanation =>
      'Daily payments accrue after each full day from the start. Patch estimates accrue after each full 42-day period. A one-time payment arrives on its start date.';

  @override
  String get plannerDateMode => 'Schedule';

  @override
  String get plannerManualDates => 'Manual dates';

  @override
  String get plannerOfficialDates => 'Known banner dates';

  @override
  String get plannerBannerSelection => 'Banner and featured item';

  @override
  String get plannerBannerUnavailable =>
      'No matching upcoming banners. You can enter manual dates.';

  @override
  String get plannerStartDate => 'Available from (local time)';

  @override
  String get plannerEndDate => 'Deadline (local time)';

  @override
  String get incomeStartDate =>
      'First period starts / payment date (local time)';

  @override
  String get incomeEndDate => 'Income ends (local time)';

  @override
  String get plannerValidationName => 'Enter a name.';

  @override
  String get plannerValidationCopies =>
      'Choose a higher ownership goal. A single attempt can target only one additional copy.';

  @override
  String get plannerValidationDates => 'The end must not precede the start.';

  @override
  String get plannerValidationExpired =>
      'This target has expired. Choose a future deadline.';

  @override
  String get plannerValidationIdentity =>
      'Select a known banner and its featured item.';

  @override
  String get plannerValidationAmount => 'Enter a positive whole number.';

  @override
  String get plannerSaveFailed =>
      'Could not save the change. Please try again.';

  @override
  String get plannerExpired => 'Expired — edit dates';

  @override
  String get plannerManualIdentityNotice =>
      'Manual targets use your chosen dates. Fate point guarantees require selecting the matching banner and weapon.';

  @override
  String get oneShotCycleTitle => 'Single attempt: cost to the next 5-star';

  @override
  String get oneShotCycleLimit => 'Maximum cost of one cycle';

  @override
  String get oneShotCycleExplanation =>
      'These probabilities describe reaching a 5-star, not obtaining the selected item. A lost attempt stops here and carries the resulting state to the next target.';

  @override
  String get selectedWeapon => 'Selected weapon for Epitomized Path';

  @override
  String get chooseWeapon => 'Choose a featured weapon';

  @override
  String oneShotItemChance(String chance) {
    return 'Modeled chance of obtaining one copy if you complete the attempt: $chance%';
  }

  @override
  String get cycleConfidence => 'Confidence of reaching a 5-star';

  @override
  String get cycleTail => 'Late 5-star in a single cycle';

  @override
  String get deleteIncome => 'Delete income source';

  @override
  String get zzzExclusiveRescreening => 'Exclusive Rescreening';

  @override
  String get zzzWEngineReverberation => 'W-Engine Reverberation';

  @override
  String openGame(String game) {
    return 'Open $game';
  }

  @override
  String gameStatusCheckFailedFor(String game) {
    return 'Could not check the $game client status.';
  }

  @override
  String accountIdentityUnavailableFor(String history) {
    return 'Gachy could not identify a UID in the newest $history session. Open $history on the other account, make sure it contains at least one record, then try again.';
  }

  @override
  String selectedAccountUnavailableFor(String history) {
    return 'The newest $history belongs to another account. Use Add account to import it, or reopen $history on the selected account.';
  }

  @override
  String gameSessionExpired(String game, String history) {
    return 'The $game session expired. Open $history once, then try again.';
  }

  @override
  String gameSessionInvalid(String game, String history) {
    return 'The cached $game session is invalid. Open $history once, then try again.';
  }

  @override
  String gameCacheMissing(String game, String history) {
    return 'No $history session was found. Open it once inside $game, then try again.';
  }

  @override
  String noRecordsInPool(String game) {
    return 'This pool has no records yet. Import from $game or add one manually.';
  }
}
