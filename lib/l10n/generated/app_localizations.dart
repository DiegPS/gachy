import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @chooseGame.
  ///
  /// In en, this message translates to:
  /// **'Choose a game'**
  String get chooseGame;

  /// No description provided for @chooseGameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the client whose gacha history you want to connect.'**
  String get chooseGameSubtitle;

  /// No description provided for @addGameAccount.
  ///
  /// In en, this message translates to:
  /// **'Add game account'**
  String get addGameAccount;

  /// No description provided for @addGameAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open the selected game\'\'s history and Gachy will identify its UID.'**
  String get addGameAccountSubtitle;

  /// No description provided for @automaticGachaImport.
  ///
  /// In en, this message translates to:
  /// **'Automatic gacha import'**
  String get automaticGachaImport;

  /// No description provided for @automaticGachaImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read the selected game\'\'s local history session and synchronize it securely.'**
  String get automaticGachaImportSubtitle;

  /// No description provided for @gameInstallationDetected.
  ///
  /// In en, this message translates to:
  /// **'{game} installation detected'**
  String gameInstallationDetected(String game);

  /// No description provided for @searchingGameInstallation.
  ///
  /// In en, this message translates to:
  /// **'Searching for {game}'**
  String searchingGameInstallation(String game);

  /// No description provided for @historyCacheReady.
  ///
  /// In en, this message translates to:
  /// **'{history} cache ready'**
  String historyCacheReady(String history);

  /// No description provided for @historyCacheNotReady.
  ///
  /// In en, this message translates to:
  /// **'{history} cache not ready'**
  String historyCacheNotReady(String history);

  /// No description provided for @prepareGameHistory.
  ///
  /// In en, this message translates to:
  /// **'Prepare {history}'**
  String prepareGameHistory(String history);

  /// No description provided for @prepareGameAccountSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Open {game} with the account you want to add.\n2. Open {history} and wait for it to load.\n3. Return to Gachy and check again.'**
  String prepareGameAccountSteps(String game, String history);

  /// No description provided for @prepareGameHistorySteps.
  ///
  /// In en, this message translates to:
  /// **'1. Open {game}.\n2. Open {history} and wait for it to load.\n3. Return to Gachy and check again.'**
  String prepareGameHistorySteps(String game, String history);

  /// No description provided for @pityForThisPool.
  ///
  /// In en, this message translates to:
  /// **'Pity calculated independently for this pool'**
  String get pityForThisPool;

  /// No description provided for @syncFromGame.
  ///
  /// In en, this message translates to:
  /// **'Sync from {game}'**
  String syncFromGame(String game);

  /// No description provided for @syncFromGameDescription.
  ///
  /// In en, this message translates to:
  /// **'Read {history} from the local game client.'**
  String syncFromGameDescription(String history);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Gachy'**
  String get appTitle;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Wish Overview'**
  String get overviewTitle;

  /// No description provided for @overviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Real-time pity tracking, pull feasibility and wish history overview'**
  String get overviewSubtitle;

  /// No description provided for @wishHistory.
  ///
  /// In en, this message translates to:
  /// **'Wish History'**
  String get wishHistory;

  /// No description provided for @pullPlanner.
  ///
  /// In en, this message translates to:
  /// **'Pull Planner'**
  String get pullPlanner;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Wish & Resource Planner'**
  String get plannerTitle;

  /// No description provided for @plannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sequential multi-banner feasibility with worst-case budgeting and income projections'**
  String get plannerSubtitle;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @statisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wish Statistics & Analysis'**
  String get statisticsTitle;

  /// No description provided for @statisticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Empirical pulling analytics based exclusively on your real local wish history'**
  String get statisticsSubtitle;

  /// No description provided for @dataAndBackup.
  ///
  /// In en, this message translates to:
  /// **'Data & Backup'**
  String get dataAndBackup;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @expandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get expandSidebar;

  /// No description provided for @collapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get collapseSidebar;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select account'**
  String get selectAccount;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccount;

  /// No description provided for @searchCommands.
  ///
  /// In en, this message translates to:
  /// **'Search commands'**
  String get searchCommands;

  /// No description provided for @importWishes.
  ///
  /// In en, this message translates to:
  /// **'Import wishes'**
  String get importWishes;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @dataImport.
  ///
  /// In en, this message translates to:
  /// **'Data import'**
  String get dataImport;

  /// No description provided for @safety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get safety;

  /// No description provided for @openPlanner.
  ///
  /// In en, this message translates to:
  /// **'Open Pull Planner'**
  String get openPlanner;

  /// No description provided for @openHistory.
  ///
  /// In en, this message translates to:
  /// **'Open Wish History'**
  String get openHistory;

  /// No description provided for @openStatistics.
  ///
  /// In en, this message translates to:
  /// **'Open Statistics & Pity Analysis'**
  String get openStatistics;

  /// No description provided for @openBackup.
  ///
  /// In en, this message translates to:
  /// **'Open Data & Backup'**
  String get openBackup;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Application Settings'**
  String get openSettings;

  /// No description provided for @createSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Create point-in-time snapshot'**
  String get createSnapshot;

  /// No description provided for @typeAction.
  ///
  /// In en, this message translates to:
  /// **'Type an action or search query…'**
  String get typeAction;

  /// No description provided for @noMatchingCommands.
  ///
  /// In en, this message translates to:
  /// **'No matching commands'**
  String get noMatchingCommands;

  /// No description provided for @applicationSettings.
  ///
  /// In en, this message translates to:
  /// **'Application Settings'**
  String get applicationSettings;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure appearance, local storage, imports and verified backups'**
  String get settingsSubtitle;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the active interface language'**
  String get languageSubtitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @interfaceTheme.
  ///
  /// In en, this message translates to:
  /// **'Interface theme'**
  String get interfaceTheme;

  /// No description provided for @interfaceThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow Windows automatically or keep a fixed appearance'**
  String get interfaceThemeSubtitle;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @compactSidebar.
  ///
  /// In en, this message translates to:
  /// **'Compact sidebar'**
  String get compactSidebar;

  /// No description provided for @compactSidebarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Collapse navigation to icons and maximize working space'**
  String get compactSidebarSubtitle;

  /// No description provided for @dataStorage.
  ///
  /// In en, this message translates to:
  /// **'Data & Storage'**
  String get dataStorage;

  /// No description provided for @databaseLocation.
  ///
  /// In en, this message translates to:
  /// **'Local SQLite database location'**
  String get databaseLocation;

  /// No description provided for @openDirectory.
  ///
  /// In en, this message translates to:
  /// **'Open directory'**
  String get openDirectory;

  /// No description provided for @storageFootprint.
  ///
  /// In en, this message translates to:
  /// **'Storage footprint'**
  String get storageFootprint;

  /// No description provided for @backupPolicies.
  ///
  /// In en, this message translates to:
  /// **'Backup & Safety Policies'**
  String get backupPolicies;

  /// No description provided for @automaticSnapshots.
  ///
  /// In en, this message translates to:
  /// **'Automatic point-in-time snapshots'**
  String get automaticSnapshots;

  /// No description provided for @automaticSnapshotsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the latest verified import today and one recovery point from the previous day or session'**
  String get automaticSnapshotsSubtitle;

  /// No description provided for @snapshotRetention.
  ///
  /// In en, this message translates to:
  /// **'Manual snapshot limit'**
  String get snapshotRetention;

  /// No description provided for @snapshotRetentionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum snapshots retained when you create recovery points manually'**
  String get snapshotRetentionSubtitle;

  /// No description provided for @snapshotNow.
  ///
  /// In en, this message translates to:
  /// **'Snapshot now'**
  String get snapshotNow;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced & Database Maintenance'**
  String get advanced;

  /// No description provided for @verifyIntegrity.
  ///
  /// In en, this message translates to:
  /// **'Verify integrity'**
  String get verifyIntegrity;

  /// No description provided for @vacuumDatabase.
  ///
  /// In en, this message translates to:
  /// **'VACUUM database'**
  String get vacuumDatabase;

  /// No description provided for @radianceCalculations.
  ///
  /// In en, this message translates to:
  /// **'Capturing Radiance calculations (5.0+)'**
  String get radianceCalculations;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get about;

  /// No description provided for @wishHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanent local database with pity recalculation and guarantee validation'**
  String get wishHistorySubtitle;

  /// No description provided for @manualEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual entry'**
  String get manualEntry;

  /// No description provided for @allRarities.
  ///
  /// In en, this message translates to:
  /// **'All rarities'**
  String get allRarities;

  /// No description provided for @allWishes.
  ///
  /// In en, this message translates to:
  /// **'All wishes'**
  String get allWishes;

  /// No description provided for @noWishesFound.
  ///
  /// In en, this message translates to:
  /// **'No wishes found'**
  String get noWishesFound;

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load wish history'**
  String get historyLoadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dateServer.
  ///
  /// In en, this message translates to:
  /// **'Date & Time (Server)'**
  String get dateServer;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemName;

  /// No description provided for @rarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get rarity;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @banner.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get banner;

  /// No description provided for @resultGuarantee.
  ///
  /// In en, this message translates to:
  /// **'Result / Guarantee'**
  String get resultGuarantee;

  /// No description provided for @showingWishes.
  ///
  /// In en, this message translates to:
  /// **'Showing {loaded} of {total} wishes'**
  String showingWishes(int loaded, int total);

  /// No description provided for @backupManagement.
  ///
  /// In en, this message translates to:
  /// **'Data & Backup Management'**
  String get backupManagement;

  /// No description provided for @backupManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified SQLite snapshots and UIGF 4.2 data portability'**
  String get backupManagementSubtitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @serverTime.
  ///
  /// In en, this message translates to:
  /// **'server time'**
  String get serverTime;

  /// No description provided for @checkingCache.
  ///
  /// In en, this message translates to:
  /// **'Checking cache'**
  String get checkingCache;

  /// No description provided for @syncingWishes.
  ///
  /// In en, this message translates to:
  /// **'Syncing wishes'**
  String get syncingWishes;

  /// No description provided for @launchSyncChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your game history…'**
  String get launchSyncChecking;

  /// No description provided for @launchSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Gachy is reading the local game cache and looking for new wishes. Your saved data remains available.'**
  String get launchSyncDescription;

  /// No description provided for @globalImportAlreadyRunning.
  ///
  /// In en, this message translates to:
  /// **'An import is already running. Gachy allows only one data import at a time.'**
  String get globalImportAlreadyRunning;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get upToDate;

  /// No description provided for @openGenshin.
  ///
  /// In en, this message translates to:
  /// **'Open Genshin'**
  String get openGenshin;

  /// No description provided for @syncWishes.
  ///
  /// In en, this message translates to:
  /// **'Sync wishes'**
  String get syncWishes;

  /// No description provided for @otherUidSynced.
  ///
  /// In en, this message translates to:
  /// **'Other UID synced'**
  String get otherUidSynced;

  /// No description provided for @openHistoryShort.
  ///
  /// In en, this message translates to:
  /// **'Open history'**
  String get openHistoryShort;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @tryLater.
  ///
  /// In en, this message translates to:
  /// **'Try later'**
  String get tryLater;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @backupPendingShort.
  ///
  /// In en, this message translates to:
  /// **'Backup pending'**
  String get backupPendingShort;

  /// No description provided for @backupPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your wishes were saved correctly. The verified recovery backup is pending and Gachy will retry it automatically.'**
  String get backupPendingMessage;

  /// No description provided for @syncCacheMissing.
  ///
  /// In en, this message translates to:
  /// **'No Wish History cache was found. Open it once inside Genshin.'**
  String get syncCacheMissing;

  /// No description provided for @syncCredentialExpired.
  ///
  /// In en, this message translates to:
  /// **'The Genshin session expired. Open Wish History once, then retry.'**
  String get syncCredentialExpired;

  /// No description provided for @syncCredentialInvalid.
  ///
  /// In en, this message translates to:
  /// **'The cached Genshin session is invalid. Open Wish History once, then retry.'**
  String get syncCredentialInvalid;

  /// No description provided for @syncNetworkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No connection to HoYoverse. Your saved history remains available.'**
  String get syncNetworkUnavailable;

  /// No description provided for @syncRateLimited.
  ///
  /// In en, this message translates to:
  /// **'HoYoverse temporarily limited requests. Wait a moment and retry.'**
  String get syncRateLimited;

  /// No description provided for @syncUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Automatic synchronization needs attention. Click to retry.'**
  String get syncUnexpected;

  /// No description provided for @syncNewWishes.
  ///
  /// In en, this message translates to:
  /// **'+{count} wishes'**
  String syncNewWishes(int count);

  /// No description provided for @syncPageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String syncPageCount(int count);

  /// No description provided for @characterBannerShort.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get characterBannerShort;

  /// No description provided for @weaponBannerShort.
  ///
  /// In en, this message translates to:
  /// **'Weapon'**
  String get weaponBannerShort;

  /// No description provided for @standardBannerShort.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standardBannerShort;

  /// No description provided for @chronicledBannerShort.
  ///
  /// In en, this message translates to:
  /// **'Chronicled'**
  String get chronicledBannerShort;

  /// No description provided for @epitomizedPathConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Epitomized Path Configuration'**
  String get epitomizedPathConfiguration;

  /// No description provided for @epitomizedPathExplanation.
  ///
  /// In en, this message translates to:
  /// **'Genshin weapon banner Fate Points cannot be derived from history alone because they reset each banner and require an in-game target selection.'**
  String get epitomizedPathExplanation;

  /// No description provided for @currentFatePoints.
  ///
  /// In en, this message translates to:
  /// **'Current Fate Points (5.0+ single-point threshold)'**
  String get currentFatePoints;

  /// No description provided for @fateConfigurationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load the weapon banner for this account. Check the active account and try again.'**
  String get fateConfigurationUnavailable;

  /// No description provided for @unknownNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Unknown / Not configured'**
  String get unknownNotConfigured;

  /// No description provided for @doNotAssumeFatePoints.
  ///
  /// In en, this message translates to:
  /// **'Do not assume 0 or 1 point'**
  String get doNotAssumeFatePoints;

  /// No description provided for @zeroFatePoints.
  ///
  /// In en, this message translates to:
  /// **'0 / 1 Fate Points'**
  String get zeroFatePoints;

  /// No description provided for @zeroFatePointsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Target weapon chosen; no off-target 5★ obtained yet'**
  String get zeroFatePointsExplanation;

  /// No description provided for @guaranteedFatePoint.
  ///
  /// In en, this message translates to:
  /// **'1 / 1 Fate Points (Guaranteed)'**
  String get guaranteedFatePoint;

  /// No description provided for @guaranteedFatePointExplanation.
  ///
  /// In en, this message translates to:
  /// **'The next 5★ weapon is guaranteed to be the selected target'**
  String get guaranteedFatePointExplanation;

  /// No description provided for @saveConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Save configuration'**
  String get saveConfiguration;

  /// No description provided for @couldNotSaveFatePoints.
  ///
  /// In en, this message translates to:
  /// **'Could not save Fate Points: {error}'**
  String couldNotSaveFatePoints(String error);

  /// No description provided for @radianceConfirmedFor.
  ///
  /// In en, this message translates to:
  /// **'Capturing Radiance confirmed for {name}'**
  String radianceConfirmedFor(String name);

  /// No description provided for @normalFiftyFiftyConfirmedFor.
  ///
  /// In en, this message translates to:
  /// **'Normal 50/50 confirmed for {name}'**
  String normalFiftyFiftyConfirmedFor(String name);

  /// No description provided for @pullCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pull} other{{count} pulls}}'**
  String pullCount(num count);

  /// No description provided for @medianPityValue.
  ///
  /// In en, this message translates to:
  /// **'Median pity: {count}'**
  String medianPityValue(int count);

  /// No description provided for @noFiveStarPulls.
  ///
  /// In en, this message translates to:
  /// **'No 5★ pulls'**
  String get noFiveStarPulls;

  /// No description provided for @winsAndLosses.
  ///
  /// In en, this message translates to:
  /// **'{wins} wins / {losses} losses'**
  String winsAndLosses(int wins, int losses);

  /// No description provided for @totalWishesTracked.
  ///
  /// In en, this message translates to:
  /// **'Total Wishes Tracked'**
  String get totalWishesTracked;

  /// No description provided for @acrossAllBannerCategories.
  ///
  /// In en, this message translates to:
  /// **'Across all banner categories'**
  String get acrossAllBannerCategories;

  /// No description provided for @averageFiveStarPity.
  ///
  /// In en, this message translates to:
  /// **'Average 5★ Pity'**
  String get averageFiveStarPity;

  /// No description provided for @fiftyFiftyWinRate.
  ///
  /// In en, this message translates to:
  /// **'50/50 Win Rate'**
  String get fiftyFiftyWinRate;

  /// No description provided for @welcomeToGachy.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Gachy'**
  String get welcomeToGachy;

  /// No description provided for @noAccountOnboarding.
  ///
  /// In en, this message translates to:
  /// **'No account is configured yet. Add a supported HoYoverse game profile or import existing data to start tracking pulls and pity.'**
  String get noAccountOnboarding;

  /// No description provided for @importFromLocalGame.
  ///
  /// In en, this message translates to:
  /// **'Import from a local game client'**
  String get importFromLocalGame;

  /// No description provided for @importExistingUigf.
  ///
  /// In en, this message translates to:
  /// **'Import a UIGF file'**
  String get importExistingUigf;

  /// No description provided for @onboardingEyebrow.
  ///
  /// In en, this message translates to:
  /// **'YOUR WISH HISTORY, FINALLY CLEAR'**
  String get onboardingEyebrow;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your wish history, made useful.'**
  String get onboardingTitle;

  /// No description provided for @onboardingBody.
  ///
  /// In en, this message translates to:
  /// **'Find your Genshin Impact, Honkai: Star Rail, or Zenless Zone Zero history, understand pity and guarantees, and keep older records available locally.'**
  String get onboardingBody;

  /// No description provided for @onboardingPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Stored locally on this device — never uploaded by Gachy'**
  String get onboardingPrivacy;

  /// No description provided for @onboardingPrimaryAction.
  ///
  /// In en, this message translates to:
  /// **'Find my game history'**
  String get onboardingPrimaryAction;

  /// No description provided for @onboardingLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your game, then open its pull history once if Gachy cannot find it.'**
  String get onboardingLocalHint;

  /// No description provided for @onboardingOtherWays.
  ///
  /// In en, this message translates to:
  /// **'Other ways to begin'**
  String get onboardingOtherWays;

  /// No description provided for @onboardingSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync only what is new'**
  String get onboardingSyncTitle;

  /// No description provided for @onboardingSyncBody.
  ///
  /// In en, this message translates to:
  /// **'After the first import, Gachy checks recent pages instead of rebuilding everything.'**
  String get onboardingSyncBody;

  /// No description provided for @onboardingPityTitle.
  ///
  /// In en, this message translates to:
  /// **'Make pity understandable'**
  String get onboardingPityTitle;

  /// No description provided for @onboardingPityBody.
  ///
  /// In en, this message translates to:
  /// **'See pity, guarantees, 50/50 results and banner history in one coherent view.'**
  String get onboardingPityBody;

  /// No description provided for @onboardingArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the history you earned'**
  String get onboardingArchiveTitle;

  /// No description provided for @onboardingArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'Older wishes remain in your local archive even after the game stops displaying them.'**
  String get onboardingArchiveBody;

  /// No description provided for @onboardingFlowSource.
  ///
  /// In en, this message translates to:
  /// **'Wish History'**
  String get onboardingFlowSource;

  /// No description provided for @onboardingFlowTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get onboardingFlowTimeline;

  /// No description provided for @onboardingFlowPity.
  ///
  /// In en, this message translates to:
  /// **'Pity'**
  String get onboardingFlowPity;

  /// No description provided for @onboardingFlowArchive.
  ///
  /// In en, this message translates to:
  /// **'Local backup'**
  String get onboardingFlowArchive;

  /// No description provided for @onboardingIllustrationDescription.
  ///
  /// In en, this message translates to:
  /// **'Wish records flowing from local game history into an organized timeline, pity indicator and protected local archive.'**
  String get onboardingIllustrationDescription;

  /// No description provided for @characterEventWish.
  ///
  /// In en, this message translates to:
  /// **'Character Event Wish'**
  String get characterEventWish;

  /// No description provided for @sharedCharacterPity.
  ///
  /// In en, this message translates to:
  /// **'Shared pity across concurrent character banners'**
  String get sharedCharacterPity;

  /// No description provided for @partialHistory.
  ///
  /// In en, this message translates to:
  /// **'Partial history'**
  String get partialHistory;

  /// No description provided for @partialHistoryPity.
  ///
  /// In en, this message translates to:
  /// **'Imported history has no recorded 5★; true pity is at least {count}.'**
  String partialHistoryPity(int count);

  /// No description provided for @radianceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Radiance: Unknown'**
  String get radianceUnknown;

  /// No description provided for @radianceUnknownExplanation.
  ///
  /// In en, this message translates to:
  /// **'Capturing Radiance cannot be determined without complete 50/50 history.'**
  String get radianceUnknownExplanation;

  /// No description provided for @priorLossStreakExplanation.
  ///
  /// In en, this message translates to:
  /// **'Consecutive 50/50 losses before the next non-guaranteed pull: {count}'**
  String priorLossStreakExplanation(int count);

  /// No description provided for @lossStreak.
  ///
  /// In en, this message translates to:
  /// **'Loss streak: {count}'**
  String lossStreak(int count);

  /// No description provided for @radianceState.
  ///
  /// In en, this message translates to:
  /// **'Radiance: {state}'**
  String radianceState(String state);

  /// No description provided for @radianceStateExplanation.
  ///
  /// In en, this message translates to:
  /// **'Capturing Radiance state: {state}'**
  String radianceStateExplanation(String state);

  /// No description provided for @pullsToHardPity.
  ///
  /// In en, this message translates to:
  /// **'{count} pulls to hard pity'**
  String pullsToHardPity(int count);

  /// No description provided for @pullsToSoftPity.
  ///
  /// In en, this message translates to:
  /// **'{count} pulls to soft pity ({threshold})'**
  String pullsToSoftPity(int count, int threshold);

  /// No description provided for @inSoftPityZone.
  ///
  /// In en, this message translates to:
  /// **'Currently in the Soft Pity zone'**
  String get inSoftPityZone;

  /// No description provided for @fourStarPityProgress.
  ///
  /// In en, this message translates to:
  /// **'4★ Pity Progress'**
  String get fourStarPityProgress;

  /// No description provided for @fourStarPityPulls.
  ///
  /// In en, this message translates to:
  /// **'{count} / 10 pulls'**
  String fourStarPityPulls(int count);

  /// No description provided for @wishReserves.
  ///
  /// In en, this message translates to:
  /// **'Wish Reserves'**
  String get wishReserves;

  /// No description provided for @editResources.
  ///
  /// In en, this message translates to:
  /// **'Edit resources'**
  String get editResources;

  /// No description provided for @wishesReady.
  ///
  /// In en, this message translates to:
  /// **'wishes ready'**
  String get wishesReady;

  /// No description provided for @primogems.
  ///
  /// In en, this message translates to:
  /// **'Primogems'**
  String get primogems;

  /// No description provided for @intertwinedFates.
  ///
  /// In en, this message translates to:
  /// **'Intertwined Fates'**
  String get intertwinedFates;

  /// No description provided for @fates.
  ///
  /// In en, this message translates to:
  /// **'Fates'**
  String get fates;

  /// No description provided for @masterlessStarglitter.
  ///
  /// In en, this message translates to:
  /// **'Masterless Starglitter'**
  String get masterlessStarglitter;

  /// No description provided for @genesisCrystals.
  ///
  /// In en, this message translates to:
  /// **'Genesis Crystals'**
  String get genesisCrystals;

  /// No description provided for @approxWishes.
  ///
  /// In en, this message translates to:
  /// **'≈ {count} wishes'**
  String approxWishes(String count);

  /// No description provided for @approxExtraFates.
  ///
  /// In en, this message translates to:
  /// **'≈ {count} extra fates'**
  String approxExtraFates(int count);

  /// No description provided for @approxExtraWishes.
  ///
  /// In en, this message translates to:
  /// **'≈ {count} extra wishes'**
  String approxExtraWishes(int count);

  /// No description provided for @setPlannerTarget.
  ///
  /// In en, this message translates to:
  /// **'Set a planner target'**
  String get setPlannerTarget;

  /// No description provided for @noTargetConfigured.
  ///
  /// In en, this message translates to:
  /// **'No target configured'**
  String get noTargetConfigured;

  /// No description provided for @compareReserves.
  ///
  /// In en, this message translates to:
  /// **'Compare these reserves with your next goal'**
  String get compareReserves;

  /// No description provided for @setTarget.
  ///
  /// In en, this message translates to:
  /// **'Set target'**
  String get setTarget;

  /// No description provided for @recentFiveStarTimeline.
  ///
  /// In en, this message translates to:
  /// **'Recent 5★ Pull Timeline'**
  String get recentFiveStarTimeline;

  /// No description provided for @latestFiveStarPulls.
  ///
  /// In en, this message translates to:
  /// **'Latest {count} 5★ pulls'**
  String latestFiveStarPulls(int count);

  /// No description provided for @noFiveStarWishesForAccount.
  ///
  /// In en, this message translates to:
  /// **'No 5★ wishes recorded yet for this account'**
  String get noFiveStarWishesForAccount;

  /// No description provided for @pityValue.
  ///
  /// In en, this message translates to:
  /// **'Pity {count}'**
  String pityValue(int count);

  /// No description provided for @fatePointsValue.
  ///
  /// In en, this message translates to:
  /// **'Fate Points {current}/{maximum}'**
  String fatePointsValue(int current, int maximum);

  /// No description provided for @fatePointUnknown.
  ///
  /// In en, this message translates to:
  /// **'Fate Point: Unknown'**
  String get fatePointUnknown;

  /// No description provided for @epitomizedPathConfiguredTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manually configured Epitomized Path target'**
  String get epitomizedPathConfiguredTooltip;

  /// No description provided for @epitomizedPathUnknownTooltip.
  ///
  /// In en, this message translates to:
  /// **'Epitomized Path is not configured. Wish history alone cannot determine Fate Points.'**
  String get epitomizedPathUnknownTooltip;

  /// No description provided for @permanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get permanent;

  /// No description provided for @pullsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} pulls left'**
  String pullsLeft(int count);

  /// No description provided for @fourStarPityValue.
  ///
  /// In en, this message translates to:
  /// **'4★ Pity: {count} / 10'**
  String fourStarPityValue(int count);

  /// No description provided for @softPityValue.
  ///
  /// In en, this message translates to:
  /// **'Soft pity: {count}'**
  String softPityValue(int count);

  /// No description provided for @epitomizedPathValue.
  ///
  /// In en, this message translates to:
  /// **'Epitomized Path: {current}/{maximum}'**
  String epitomizedPathValue(int current, int maximum);

  /// No description provided for @epitomizedPathNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Epitomized Path: Not configured'**
  String get epitomizedPathNotConfigured;

  /// No description provided for @setCurrentFatePoint.
  ///
  /// In en, this message translates to:
  /// **'Set current Fate Point'**
  String get setCurrentFatePoint;

  /// No description provided for @noPlannerTargetSet.
  ///
  /// In en, this message translates to:
  /// **'No Planner Target Set'**
  String get noPlannerTargetSet;

  /// No description provided for @tapToSetGoal.
  ///
  /// In en, this message translates to:
  /// **'Tap to set your next character or weapon goal'**
  String get tapToSetGoal;

  /// No description provided for @nextTargetGoal.
  ///
  /// In en, this message translates to:
  /// **'Next Target Goal'**
  String get nextTargetGoal;

  /// No description provided for @targetDate.
  ///
  /// In en, this message translates to:
  /// **'Target: {date}'**
  String targetDate(String date);

  /// No description provided for @reservesOutOf.
  ///
  /// In en, this message translates to:
  /// **'Reserves: {available} / {required} pulls'**
  String reservesOutOf(int available, int required);

  /// No description provided for @worstCaseCovered.
  ///
  /// In en, this message translates to:
  /// **'100% (Worst case covered)'**
  String get worstCaseCovered;

  /// No description provided for @towardsWorstCase.
  ///
  /// In en, this message translates to:
  /// **'{percent}% towards worst case'**
  String towardsWorstCase(int percent);

  /// No description provided for @priorityHardLock.
  ///
  /// In en, this message translates to:
  /// **'Hard lock'**
  String get priorityHardLock;

  /// No description provided for @priorityFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get priorityFlexible;

  /// No description provided for @feasibilitySafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get feasibilitySafe;

  /// No description provided for @feasibilityRisk.
  ///
  /// In en, this message translates to:
  /// **'At risk'**
  String get feasibilityRisk;

  /// No description provided for @feasibilityInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient'**
  String get feasibilityInsufficient;

  /// No description provided for @feasibilityInvalidChronology.
  ///
  /// In en, this message translates to:
  /// **'Invalid chronology'**
  String get feasibilityInvalidChronology;

  /// No description provided for @beginnerBannerShort.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get beginnerBannerShort;

  /// No description provided for @guaranteed.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed'**
  String get guaranteed;

  /// No description provided for @guaranteeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Guarantee: Unknown'**
  String get guaranteeUnknown;

  /// No description provided for @guaranteedTooltip.
  ///
  /// In en, this message translates to:
  /// **'The next 5★ character will be the featured character.'**
  String get guaranteedTooltip;

  /// No description provided for @fiftyFiftyTooltip.
  ///
  /// In en, this message translates to:
  /// **'The next 5★ has the standard 50/50 win chance.'**
  String get fiftyFiftyTooltip;

  /// No description provided for @guaranteeUnknownTooltip.
  ///
  /// In en, this message translates to:
  /// **'The imported history does not contain enough previous wishes to determine this state.'**
  String get guaranteeUnknownTooltip;

  /// No description provided for @capturingRadiance.
  ///
  /// In en, this message translates to:
  /// **'Capturing Radiance'**
  String get capturingRadiance;

  /// No description provided for @capturingRadianceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pink wish animation confirmed by the user'**
  String get capturingRadianceTooltip;

  /// No description provided for @possibleRadiance.
  ///
  /// In en, this message translates to:
  /// **'Radiance?'**
  String get possibleRadiance;

  /// No description provided for @possibleRadianceTooltip.
  ///
  /// In en, this message translates to:
  /// **'This pull matches a Capturing Radiance pattern. Open it to confirm.'**
  String get possibleRadianceTooltip;

  /// No description provided for @wonFiftyFifty.
  ///
  /// In en, this message translates to:
  /// **'Won 50/50'**
  String get wonFiftyFifty;

  /// No description provided for @lostFiftyFifty.
  ///
  /// In en, this message translates to:
  /// **'Lost 50/50'**
  String get lostFiftyFifty;

  /// No description provided for @wonSeventyFiveTwentyFive.
  ///
  /// In en, this message translates to:
  /// **'Won 75/25'**
  String get wonSeventyFiveTwentyFive;

  /// No description provided for @lostSeventyFiveTwentyFive.
  ///
  /// In en, this message translates to:
  /// **'Lost 75/25'**
  String get lostSeventyFiveTwentyFive;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @featuredItem.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featuredItem;

  /// No description provided for @confirmFiftyFiftyOutcome.
  ///
  /// In en, this message translates to:
  /// **'Won the 50/50?'**
  String get confirmFiftyFiftyOutcome;

  /// No description provided for @confirmSeventyFiveTwentyFiveOutcome.
  ///
  /// In en, this message translates to:
  /// **'Won the 75/25?'**
  String get confirmSeventyFiveTwentyFiveOutcome;

  /// No description provided for @featuredUnknownAcquisitionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Featured item. The imported history does not contain enough earlier wishes to determine whether it was guaranteed or a 50/50 win.'**
  String get featuredUnknownAcquisitionTooltip;

  /// No description provided for @featuredUnknownWeaponAcquisitionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Featured weapon. Open its details to confirm whether it was guaranteed or a 75/25 win.'**
  String get featuredUnknownWeaponAcquisitionTooltip;

  /// No description provided for @wonFiftyFiftyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Won 50/50: maximum-luck outcome; pity and guarantee were preserved.'**
  String get wonFiftyFiftyTooltip;

  /// No description provided for @guaranteedPullTooltip.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed pull secured by the previous off-banner result.'**
  String get guaranteedPullTooltip;

  /// No description provided for @lostFiftyFiftyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lost 50/50: the next 5★ is guaranteed.'**
  String get lostFiftyFiftyTooltip;

  /// No description provided for @wonSeventyFiveTwentyFiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Won 75/25: obtained a featured weapon without using a guarantee.'**
  String get wonSeventyFiveTwentyFiveTooltip;

  /// No description provided for @lostSeventyFiveTwentyFiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lost 75/25: the next 5★ weapon is guaranteed to be featured.'**
  String get lostSeventyFiveTwentyFiveTooltip;

  /// No description provided for @standardWishTooltip.
  ///
  /// In en, this message translates to:
  /// **'Standard wish banner; the 50/50 mechanic does not apply.'**
  String get standardWishTooltip;

  /// No description provided for @inspectFiveStarDetails.
  ///
  /// In en, this message translates to:
  /// **'Inspect 5★ details'**
  String get inspectFiveStarDetails;

  /// No description provided for @copyItemName.
  ///
  /// In en, this message translates to:
  /// **'Copy item name'**
  String get copyItemName;

  /// No description provided for @copiedItemToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied “{name}” to the clipboard'**
  String copiedItemToClipboard(String name);

  /// No description provided for @deleteRecord.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get deleteRecord;

  /// No description provided for @wishDeleted.
  ///
  /// In en, this message translates to:
  /// **'Wish “{name}” deleted'**
  String wishDeleted(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @importEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Import…'**
  String get importEllipsis;

  /// No description provided for @syncFromGenshin.
  ///
  /// In en, this message translates to:
  /// **'Sync from Genshin'**
  String get syncFromGenshin;

  /// No description provided for @characterEvent.
  ///
  /// In en, this message translates to:
  /// **'Character Event'**
  String get characterEvent;

  /// No description provided for @weaponEvent.
  ///
  /// In en, this message translates to:
  /// **'Weapon Event'**
  String get weaponEvent;

  /// No description provided for @standardWish.
  ///
  /// In en, this message translates to:
  /// **'Standard Wish'**
  String get standardWish;

  /// No description provided for @beginnerWish.
  ///
  /// In en, this message translates to:
  /// **'Beginner Wish'**
  String get beginnerWish;

  /// No description provided for @hsrCharacterEvent.
  ///
  /// In en, this message translates to:
  /// **'Character Event Warp'**
  String get hsrCharacterEvent;

  /// No description provided for @hsrLightConeEvent.
  ///
  /// In en, this message translates to:
  /// **'Light Cone Event Warp'**
  String get hsrLightConeEvent;

  /// No description provided for @hsrCollaborationCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character Collaboration Warp'**
  String get hsrCollaborationCharacter;

  /// No description provided for @hsrCollaborationLightCone.
  ///
  /// In en, this message translates to:
  /// **'Light Cone Collaboration Warp'**
  String get hsrCollaborationLightCone;

  /// No description provided for @hsrStandard.
  ///
  /// In en, this message translates to:
  /// **'Stellar Warp'**
  String get hsrStandard;

  /// No description provided for @hsrDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure Warp'**
  String get hsrDeparture;

  /// No description provided for @zzzExclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive Channel'**
  String get zzzExclusive;

  /// No description provided for @zzzWEngine.
  ///
  /// In en, this message translates to:
  /// **'W-Engine Channel'**
  String get zzzWEngine;

  /// No description provided for @zzzStable.
  ///
  /// In en, this message translates to:
  /// **'Stable Channel'**
  String get zzzStable;

  /// No description provided for @zzzBangboo.
  ///
  /// In en, this message translates to:
  /// **'Bangboo Channel'**
  String get zzzBangboo;

  /// No description provided for @unknownPool.
  ///
  /// In en, this message translates to:
  /// **'Unknown pool'**
  String get unknownPool;

  /// No description provided for @searchWishHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Search items, weapons or banners…'**
  String get searchWishHistoryHint;

  /// No description provided for @fiveStarOnly.
  ///
  /// In en, this message translates to:
  /// **'5★ only'**
  String get fiveStarOnly;

  /// No description provided for @fourStarOnly.
  ///
  /// In en, this message translates to:
  /// **'4★ only'**
  String get fourStarOnly;

  /// No description provided for @threeStarOnly.
  ///
  /// In en, this message translates to:
  /// **'3★ only'**
  String get threeStarOnly;

  /// No description provided for @noWishSearchMatches.
  ///
  /// In en, this message translates to:
  /// **'No records match “{query}”. Adjust the filters or search text.'**
  String noWishSearchMatches(String query);

  /// No description provided for @noWishesInBanner.
  ///
  /// In en, this message translates to:
  /// **'This banner has no wish records yet. Import from Genshin or add one manually.'**
  String get noWishesInBanner;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importData;

  /// No description provided for @fiveStarPity.
  ///
  /// In en, this message translates to:
  /// **'5★ Pity'**
  String get fiveStarPity;

  /// No description provided for @fourStarPity.
  ///
  /// In en, this message translates to:
  /// **'4★ Pity'**
  String get fourStarPity;

  /// No description provided for @character.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get character;

  /// No description provided for @weapon.
  ///
  /// In en, this message translates to:
  /// **'Weapon'**
  String get weapon;

  /// No description provided for @afterPreviousFiveStar.
  ///
  /// In en, this message translates to:
  /// **'after {name}'**
  String afterPreviousFiveStar(String name);

  /// No description provided for @fiveStarWishInspection.
  ///
  /// In en, this message translates to:
  /// **'5★ Wish Inspection'**
  String get fiveStarWishInspection;

  /// No description provided for @chainAndGuaranteeHistory.
  ///
  /// In en, this message translates to:
  /// **'Chain analysis and guarantee history'**
  String get chainAndGuaranteeHistory;

  /// No description provided for @fiveStarRarity.
  ///
  /// In en, this message translates to:
  /// **'5★ Rarity'**
  String get fiveStarRarity;

  /// No description provided for @obtainedAtPity.
  ///
  /// In en, this message translates to:
  /// **'Obtained at pity'**
  String get obtainedAtPity;

  /// No description provided for @pullResult.
  ///
  /// In en, this message translates to:
  /// **'Pull result'**
  String get pullResult;

  /// No description provided for @previousFiveStarInChain.
  ///
  /// In en, this message translates to:
  /// **'Previous 5★ in chain'**
  String get previousFiveStarInChain;

  /// No description provided for @noneRecordedInHistory.
  ///
  /// In en, this message translates to:
  /// **'None recorded in history'**
  String get noneRecordedInHistory;

  /// No description provided for @nextPullGuaranteeState.
  ///
  /// In en, this message translates to:
  /// **'Next-pull guarantee state'**
  String get nextPullGuaranteeState;

  /// No description provided for @fiftyFiftyReset.
  ///
  /// In en, this message translates to:
  /// **'50/50 (reset)'**
  String get fiftyFiftyReset;

  /// No description provided for @seventyFiveTwentyFiveReset.
  ///
  /// In en, this message translates to:
  /// **'75/25 (reset)'**
  String get seventyFiveTwentyFiveReset;

  /// No description provided for @nextFiveStarGuaranteed.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed (next 5★ is featured)'**
  String get nextFiveStarGuaranteed;

  /// No description provided for @pullTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Pull timestamp'**
  String get pullTimestamp;

  /// No description provided for @importSource.
  ///
  /// In en, this message translates to:
  /// **'Import source'**
  String get importSource;

  /// No description provided for @acquisitionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you already have a guarantee before obtaining {name}?'**
  String acquisitionQuestion(String name);

  /// No description provided for @acquisitionConfirmationSemantics.
  ///
  /// In en, this message translates to:
  /// **'Previous guarantee confirmation for {name}'**
  String acquisitionConfirmationSemantics(String name);

  /// No description provided for @acquisitionEvidenceExplanation.
  ///
  /// In en, this message translates to:
  /// **'This is the first visible featured 5★ in the chain. Confirm the earlier guarantee state so Gachy can classify it correctly.'**
  String get acquisitionEvidenceExplanation;

  /// No description provided for @acquisitionWon.
  ///
  /// In en, this message translates to:
  /// **'No, won {ratio}'**
  String acquisitionWon(String ratio);

  /// No description provided for @acquisitionWonChecked.
  ///
  /// In en, this message translates to:
  /// **'Won {ratio} ✓'**
  String acquisitionWonChecked(String ratio);

  /// No description provided for @acquisitionGuaranteed.
  ///
  /// In en, this message translates to:
  /// **'Yes, it was guaranteed'**
  String get acquisitionGuaranteed;

  /// No description provided for @acquisitionGuaranteedChecked.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed ✓'**
  String get acquisitionGuaranteedChecked;

  /// No description provided for @crossGameOutcomeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What happened when you obtained {name}?'**
  String crossGameOutcomeQuestion(String name);

  /// No description provided for @crossGameOutcomeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Gachy does not yet have a verified historical featured-item catalog for this game. Your answer lets it calculate the next guarantee without guessing.'**
  String get crossGameOutcomeExplanation;

  /// No description provided for @acquisitionLost.
  ///
  /// In en, this message translates to:
  /// **'Lost {ratio} (standard item)'**
  String acquisitionLost(String ratio);

  /// No description provided for @acquisitionLostChecked.
  ///
  /// In en, this message translates to:
  /// **'Lost {ratio} ✓'**
  String acquisitionLostChecked(String ratio);

  /// No description provided for @acquisitionLossSavedFor.
  ///
  /// In en, this message translates to:
  /// **'Loss recorded for {name}'**
  String acquisitionLossSavedFor(String name);

  /// No description provided for @acquisitionWinSavedFor.
  ///
  /// In en, this message translates to:
  /// **'Win confirmed for {name}'**
  String acquisitionWinSavedFor(String name);

  /// No description provided for @acquisitionGuaranteeSavedFor.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed pull confirmed for {name}'**
  String acquisitionGuaranteeSavedFor(String name);

  /// No description provided for @radianceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did Capturing Radiance trigger for {name}?'**
  String radianceQuestion(String name);

  /// No description provided for @pinkAnimationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Pink animation confirmed for {name}.'**
  String pinkAnimationConfirmed(String name);

  /// No description provided for @normalGoldConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Normal gold animation confirmed for {name}.'**
  String normalGoldConfirmed(String name);

  /// No description provided for @radianceConfirmationSemantics.
  ///
  /// In en, this message translates to:
  /// **'Capturing Radiance confirmation for {name}'**
  String radianceConfirmationSemantics(String name);

  /// No description provided for @radianceEvidenceExplanation.
  ///
  /// In en, this message translates to:
  /// **'This pull followed two recorded 50/50 loss cycles. The wish API does not save the animation, so your confirmation is required.'**
  String get radianceEvidenceExplanation;

  /// No description provided for @pinkAnimationChecked.
  ///
  /// In en, this message translates to:
  /// **'Pink animation ✓'**
  String get pinkAnimationChecked;

  /// No description provided for @yesPinkAnimation.
  ///
  /// In en, this message translates to:
  /// **'Yes, pink animation'**
  String get yesPinkAnimation;

  /// No description provided for @normalGoldChecked.
  ///
  /// In en, this message translates to:
  /// **'Normal gold ✓'**
  String get normalGoldChecked;

  /// No description provided for @noNormalGold.
  ///
  /// In en, this message translates to:
  /// **'No, normal gold'**
  String get noNormalGold;

  /// No description provided for @sourceAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic sync'**
  String get sourceAutomatic;

  /// No description provided for @sourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual entry'**
  String get sourceManual;

  /// No description provided for @sourceImport.
  ///
  /// In en, this message translates to:
  /// **'File import'**
  String get sourceImport;

  /// No description provided for @sourcePaimonBackup.
  ///
  /// In en, this message translates to:
  /// **'Paimon.moe import'**
  String get sourcePaimonBackup;

  /// No description provided for @sourceBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup restore'**
  String get sourceBackupRestore;

  /// No description provided for @manualWishEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual Wish Entry'**
  String get manualWishEntry;

  /// No description provided for @manualWishEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a missing wish and recalculate its pity chain automatically'**
  String get manualWishEntrySubtitle;

  /// No description provided for @invalidThreeStarCharacter.
  ///
  /// In en, this message translates to:
  /// **'Impossible state: 3★ characters do not exist in Genshin Impact.'**
  String get invalidThreeStarCharacter;

  /// No description provided for @invalidWeaponOnCharacterBanner.
  ///
  /// In en, this message translates to:
  /// **'Impossible state: 5★ weapons cannot be obtained from Character Event banners.'**
  String get invalidWeaponOnCharacterBanner;

  /// No description provided for @invalidCharacterOnWeaponBanner.
  ///
  /// In en, this message translates to:
  /// **'Impossible state: 5★ characters cannot be obtained from Weapon Event banners.'**
  String get invalidCharacterOnWeaponBanner;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Columbina, Mona or Favonius Sword'**
  String get itemNameHint;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get changeDate;

  /// No description provided for @bannerType.
  ///
  /// In en, this message translates to:
  /// **'Banner type'**
  String get bannerType;

  /// No description provided for @rarityValue.
  ///
  /// In en, this message translates to:
  /// **'{rarity}★ Rarity'**
  String rarityValue(int rarity);

  /// No description provided for @itemType.
  ///
  /// In en, this message translates to:
  /// **'Item type'**
  String get itemType;

  /// No description provided for @confirmManualWish.
  ///
  /// In en, this message translates to:
  /// **'I confirm this wish is accurate. Adding it will recalculate the pity chain for this banner automatically.'**
  String get confirmManualWish;

  /// No description provided for @addWish.
  ///
  /// In en, this message translates to:
  /// **'Add wish'**
  String get addWish;

  /// No description provided for @addPlannerTarget.
  ///
  /// In en, this message translates to:
  /// **'Add planner target'**
  String get addPlannerTarget;

  /// No description provided for @addPlannerTargetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Specify the character or weapon, ownership and priority strategy'**
  String get addPlannerTargetSubtitle;

  /// No description provided for @targetName.
  ///
  /// In en, this message translates to:
  /// **'Target name'**
  String get targetName;

  /// No description provided for @targetNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Columbina, Mavuika or Capitano'**
  String get targetNameHint;

  /// No description provided for @currentOwnership.
  ///
  /// In en, this message translates to:
  /// **'Current ownership'**
  String get currentOwnership;

  /// No description provided for @targetGoal.
  ///
  /// In en, this message translates to:
  /// **'Target goal'**
  String get targetGoal;

  /// No description provided for @copiesNeeded.
  ///
  /// In en, this message translates to:
  /// **'Copies needed'**
  String get copiesNeeded;

  /// No description provided for @unownedCopies.
  ///
  /// In en, this message translates to:
  /// **'Unowned (0 copies)'**
  String get unownedCopies;

  /// No description provided for @copyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 copy} other{{count} copies}}'**
  String copyCount(int count);

  /// No description provided for @copyCountNeeded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 copy needed} other{{count} copies needed}}'**
  String copyCountNeeded(int count);

  /// No description provided for @priorityStrategy.
  ///
  /// In en, this message translates to:
  /// **'Priority strategy'**
  String get priorityStrategy;

  /// No description provided for @priorityHardLockDescription.
  ///
  /// In en, this message translates to:
  /// **'Must be secured before lower-priority targets'**
  String get priorityHardLockDescription;

  /// No description provided for @priorityFlexibleDescription.
  ///
  /// In en, this message translates to:
  /// **'May be skipped if reserves become insufficient'**
  String get priorityFlexibleDescription;

  /// No description provided for @saveTarget.
  ///
  /// In en, this message translates to:
  /// **'Save target'**
  String get saveTarget;

  /// No description provided for @incomeSources.
  ///
  /// In en, this message translates to:
  /// **'Income sources'**
  String get incomeSources;

  /// No description provided for @addTarget.
  ///
  /// In en, this message translates to:
  /// **'Add target'**
  String get addTarget;

  /// No description provided for @chronologyCausalityConflict.
  ///
  /// In en, this message translates to:
  /// **'Chronology causality conflict'**
  String get chronologyCausalityConflict;

  /// No description provided for @immediateReserves.
  ///
  /// In en, this message translates to:
  /// **'Immediate reserves'**
  String get immediateReserves;

  /// No description provided for @primosAndFates.
  ///
  /// In en, this message translates to:
  /// **'{primos} primogems + {fates} fates'**
  String primosAndFates(int primos, int fates);

  /// No description provided for @projectedFutureIncome.
  ///
  /// In en, this message translates to:
  /// **'Projected future income'**
  String get projectedFutureIncome;

  /// No description provided for @fromEnabledIncomeSources.
  ///
  /// In en, this message translates to:
  /// **'From enabled dailies and events'**
  String get fromEnabledIncomeSources;

  /// No description provided for @totalAvailableWishes.
  ///
  /// In en, this message translates to:
  /// **'Total available wishes'**
  String get totalAvailableWishes;

  /// No description provided for @immediatePlusProjected.
  ///
  /// In en, this message translates to:
  /// **'Immediate + projected'**
  String get immediatePlusProjected;

  /// No description provided for @worstCaseBudgetNeeded.
  ///
  /// In en, this message translates to:
  /// **'Worst-case budget needed'**
  String get worstCaseBudgetNeeded;

  /// No description provided for @sequentialTargetsQueue.
  ///
  /// In en, this message translates to:
  /// **'Sequential target queue'**
  String get sequentialTargetsQueue;

  /// No description provided for @updateResourceReserves.
  ///
  /// In en, this message translates to:
  /// **'Update resource reserves'**
  String get updateResourceReserves;

  /// No description provided for @updateResourceReservesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manually adjust your current in-game currencies'**
  String get updateResourceReservesSubtitle;

  /// No description provided for @primogemsConversionLabel.
  ///
  /// In en, this message translates to:
  /// **'Primogems (160 = 1 wish)'**
  String get primogemsConversionLabel;

  /// No description provided for @acquaintFatesStandard.
  ///
  /// In en, this message translates to:
  /// **'Acquaint Fates (standard)'**
  String get acquaintFatesStandard;

  /// No description provided for @saveReserves.
  ///
  /// In en, this message translates to:
  /// **'Save reserves'**
  String get saveReserves;

  /// No description provided for @configurableIncomeSources.
  ///
  /// In en, this message translates to:
  /// **'Configurable income sources'**
  String get configurableIncomeSources;

  /// No description provided for @configurableIncomeSourcesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add or edit future income, amounts and dates'**
  String get configurableIncomeSourcesSubtitle;

  /// No description provided for @incomeOptInExplanation.
  ///
  /// In en, this message translates to:
  /// **'New sources start disabled. Set their amount and dates, then enable the income you expect to receive.'**
  String get incomeOptInExplanation;

  /// No description provided for @primogemsWithFrequency.
  ///
  /// In en, this message translates to:
  /// **'{amount} primogems ({frequency})'**
  String primogemsWithFrequency(int amount, String frequency);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @priorityOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get priorityOptional;

  /// No description provided for @priorityOptionalDescription.
  ///
  /// In en, this message translates to:
  /// **'Pull only if later hard-lock targets remain safe'**
  String get priorityOptionalDescription;

  /// No description provided for @priorityOneShot.
  ///
  /// In en, this message translates to:
  /// **'One shot'**
  String get priorityOneShot;

  /// No description provided for @priorityOneShotDescription.
  ///
  /// In en, this message translates to:
  /// **'Make one limited 50/50 attempt (one pity cycle)'**
  String get priorityOneShotDescription;

  /// No description provided for @pullScenariosFor.
  ///
  /// In en, this message translates to:
  /// **'Pull scenarios for {name} ({transition})'**
  String pullScenariosFor(String name, String transition);

  /// No description provided for @cumulativeBudget.
  ///
  /// In en, this message translates to:
  /// **'Cumulative budget: {count} pulls'**
  String cumulativeBudget(int count);

  /// No description provided for @expectedAverage.
  ///
  /// In en, this message translates to:
  /// **'Expected (average)'**
  String get expectedAverage;

  /// No description provided for @modeledAverage.
  ///
  /// In en, this message translates to:
  /// **'Modeled average (~50%)'**
  String get modeledAverage;

  /// No description provided for @safeProbability.
  ///
  /// In en, this message translates to:
  /// **'Safe ({probability})'**
  String safeProbability(String probability);

  /// No description provided for @highConfidenceMargin.
  ///
  /// In en, this message translates to:
  /// **'High-confidence margin'**
  String get highConfidenceMargin;

  /// No description provided for @badLuckProbability.
  ///
  /// In en, this message translates to:
  /// **'Bad luck ({probability})'**
  String badLuckProbability(String probability);

  /// No description provided for @adverseFiftyFifty.
  ///
  /// In en, this message translates to:
  /// **'Adverse 50/50 and soft pity'**
  String get adverseFiftyFifty;

  /// No description provided for @worstCase.
  ///
  /// In en, this message translates to:
  /// **'Worst case'**
  String get worstCase;

  /// No description provided for @mechanicalGuaranteeCeiling.
  ///
  /// In en, this message translates to:
  /// **'Mechanical guarantee ceiling'**
  String get mechanicalGuaranteeCeiling;

  /// No description provided for @resourceBannerRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Resource and banner roadmap'**
  String get resourceBannerRoadmap;

  /// No description provided for @totalProjectedReserves.
  ///
  /// In en, this message translates to:
  /// **'Total projected reserves: {count} wishes'**
  String totalProjectedReserves(int count);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @wishesReadyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} wishes ready'**
  String wishesReadyCount(int count);

  /// No description provided for @averagePullsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} average pulls'**
  String averagePullsShort(int count);

  /// No description provided for @worstAndVerdict.
  ///
  /// In en, this message translates to:
  /// **'{count} worst case • {verdict}'**
  String worstAndVerdict(int count, String verdict);

  /// No description provided for @incomeWishesShort.
  ///
  /// In en, this message translates to:
  /// **'+{count} wishes income'**
  String incomeWishesShort(int count);

  /// No description provided for @noFutureIncome.
  ///
  /// In en, this message translates to:
  /// **'No future income'**
  String get noFutureIncome;

  /// No description provided for @projectedBalance.
  ///
  /// In en, this message translates to:
  /// **'Projected balance'**
  String get projectedBalance;

  /// No description provided for @surplusWorstCase.
  ///
  /// In en, this message translates to:
  /// **'+{count} surplus (worst case)'**
  String surplusWorstCase(int count);

  /// No description provided for @deficitWorstCase.
  ///
  /// In en, this message translates to:
  /// **'{count} deficit (worst case)'**
  String deficitWorstCase(int count);

  /// No description provided for @worstPulls.
  ///
  /// In en, this message translates to:
  /// **'Worst: {count} pulls'**
  String worstPulls(int count);

  /// No description provided for @expectedPulls.
  ///
  /// In en, this message translates to:
  /// **'Expected: {count} pulls'**
  String expectedPulls(int count);

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @removeTarget.
  ///
  /// In en, this message translates to:
  /// **'Remove target'**
  String get removeTarget;

  /// No description provided for @acrossAllBannerHistory.
  ///
  /// In en, this message translates to:
  /// **'Across all banner history'**
  String get acrossAllBannerHistory;

  /// No description provided for @medianPity.
  ///
  /// In en, this message translates to:
  /// **'Median pity'**
  String get medianPity;

  /// No description provided for @halfFiveStarsByPoint.
  ///
  /// In en, this message translates to:
  /// **'Half of your 5★ pulls arrived by this point'**
  String get halfFiveStarsByPoint;

  /// No description provided for @overallFourStarRate.
  ///
  /// In en, this message translates to:
  /// **'Overall 4★ rate'**
  String get overallFourStarRate;

  /// No description provided for @observedRateAllWishes.
  ///
  /// In en, this message translates to:
  /// **'Observed rate across every tracked wish'**
  String get observedRateAllWishes;

  /// No description provided for @earliestFiveStarPull.
  ///
  /// In en, this message translates to:
  /// **'Earliest 5★ pull'**
  String get earliestFiveStarPull;

  /// No description provided for @luckiestRecordedArrival.
  ///
  /// In en, this message translates to:
  /// **'Your luckiest recorded arrival'**
  String get luckiestRecordedArrival;

  /// No description provided for @latestFiveStarPull.
  ///
  /// In en, this message translates to:
  /// **'Latest 5★ pull'**
  String get latestFiveStarPull;

  /// No description provided for @longestRecordedWait.
  ///
  /// In en, this message translates to:
  /// **'Your longest recorded wait'**
  String get longestRecordedWait;

  /// No description provided for @pityCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pity'**
  String pityCount(int count);

  /// No description provided for @fiveAndFourStarSummary.
  ///
  /// In en, this message translates to:
  /// **'{fiveStars} 5★ / {fourStars} 4★ pulls'**
  String fiveAndFourStarSummary(int fiveStars, int fourStars);

  /// No description provided for @wishesInLocalHistory.
  ///
  /// In en, this message translates to:
  /// **'wishes in your local history'**
  String get wishesInLocalHistory;

  /// No description provided for @fiveStarPulls.
  ///
  /// In en, this message translates to:
  /// **'5★ pulls'**
  String get fiveStarPulls;

  /// No description provided for @fourStarPulls.
  ///
  /// In en, this message translates to:
  /// **'4★ pulls'**
  String get fourStarPulls;

  /// No description provided for @fiveStarShare.
  ///
  /// In en, this message translates to:
  /// **'5★ share'**
  String get fiveStarShare;

  /// No description provided for @fiftyFiftyOutcomeRate.
  ///
  /// In en, this message translates to:
  /// **'50/50 outcome rate'**
  String get fiftyFiftyOutcomeRate;

  /// No description provided for @wonAndLost.
  ///
  /// In en, this message translates to:
  /// **'{wins} won / {losses} lost'**
  String wonAndLost(int wins, int losses);

  /// No description provided for @fiftyFiftyWinRateLabel.
  ///
  /// In en, this message translates to:
  /// **'50/50 win rate'**
  String get fiftyFiftyWinRateLabel;

  /// No description provided for @noFiftyFiftyOutcomes.
  ///
  /// In en, this message translates to:
  /// **'No 50/50 outcomes recorded'**
  String get noFiftyFiftyOutcomes;

  /// No description provided for @wonFiftyFiftyPulls.
  ///
  /// In en, this message translates to:
  /// **'Won 50/50 ({count} pulls)'**
  String wonFiftyFiftyPulls(int count);

  /// No description provided for @lostFiftyFiftyPulls.
  ///
  /// In en, this message translates to:
  /// **'Lost 50/50 ({count} pulls)'**
  String lostFiftyFiftyPulls(int count);

  /// No description provided for @bannerBreakdownPerformance.
  ///
  /// In en, this message translates to:
  /// **'Banner breakdown and performance'**
  String get bannerBreakdownPerformance;

  /// No description provided for @wishesTrackedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} wishes tracked'**
  String wishesTrackedCount(int count);

  /// No description provided for @fiveStarsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} five-stars'**
  String fiveStarsCount(int count);

  /// No description provided for @fourStarsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} four-stars'**
  String fourStarsCount(int count);

  /// No description provided for @averagePityShort.
  ///
  /// In en, this message translates to:
  /// **'{value} average pity'**
  String averagePityShort(String value);

  /// No description provided for @hardPityValue.
  ///
  /// In en, this message translates to:
  /// **'Hard pity: {count}'**
  String hardPityValue(int count);

  /// No description provided for @fiveStarPityDistribution.
  ///
  /// In en, this message translates to:
  /// **'5★ pity distribution'**
  String get fiveStarPityDistribution;

  /// No description provided for @peakPityZone.
  ///
  /// In en, this message translates to:
  /// **'Peak zone: {range} pulls ({percentage}%)'**
  String peakPityZone(String range, String percentage);

  /// No description provided for @noFiveStarPullsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No 5★ pulls recorded'**
  String get noFiveStarPullsRecorded;

  /// No description provided for @distributionTooltip.
  ///
  /// In en, this message translates to:
  /// **'{range} pulls: {count} five-stars ({percentage}%)'**
  String distributionTooltip(String range, int count, String percentage);

  /// No description provided for @teyvatChronicles.
  ///
  /// In en, this message translates to:
  /// **'Teyvat Chronicles and Curiosities'**
  String get teyvatChronicles;

  /// No description provided for @teyvatChroniclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Anecdotes, luck records, habits and unusual facts derived from your wish history.'**
  String get teyvatChroniclesSubtitle;

  /// No description provided for @astralExpressChronicles.
  ///
  /// In en, this message translates to:
  /// **'Astral Express Chronicles and Curiosities'**
  String get astralExpressChronicles;

  /// No description provided for @astralExpressChroniclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Anecdotes, luck records, habits and unusual facts derived from your warp history.'**
  String get astralExpressChroniclesSubtitle;

  /// No description provided for @newEriduChronicles.
  ///
  /// In en, this message translates to:
  /// **'New Eridu Chronicles and Curiosities'**
  String get newEriduChronicles;

  /// No description provided for @newEriduChroniclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Anecdotes, luck records, habits and unusual facts derived from your signal search history.'**
  String get newEriduChroniclesSubtitle;

  /// No description provided for @tooFewWishes.
  ///
  /// In en, this message translates to:
  /// **'Too few wishes recorded'**
  String get tooFewWishes;

  /// No description provided for @unlockInsightsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Import your history or keep gachyng in Teyvat to unlock your destiny profile, personal nemesis and streaks.'**
  String get unlockInsightsExplanation;

  /// No description provided for @extremesOfFate.
  ///
  /// In en, this message translates to:
  /// **'Extremes of Fate: Glory vs. Endurance'**
  String get extremesOfFate;

  /// No description provided for @pityRecords.
  ///
  /// In en, this message translates to:
  /// **'Pity records'**
  String get pityRecords;

  /// No description provided for @extremesNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'At least two 5★ pulls are required to compare your extremes of luck and endurance.'**
  String get extremesNeedTwo;

  /// No description provided for @luckiestPull.
  ///
  /// In en, this message translates to:
  /// **'The luckiest'**
  String get luckiestPull;

  /// No description provided for @maximumFortune.
  ///
  /// In en, this message translates to:
  /// **'Maximum fortune'**
  String get maximumFortune;

  /// No description provided for @hardestPull.
  ///
  /// In en, this message translates to:
  /// **'The most resilient'**
  String get hardestPull;

  /// No description provided for @testOfPatience.
  ///
  /// In en, this message translates to:
  /// **'Test of patience'**
  String get testOfPatience;

  /// No description provided for @primogemCost.
  ///
  /// In en, this message translates to:
  /// **'({count} primogems)'**
  String primogemCost(String count);

  /// No description provided for @destinyProfile.
  ///
  /// In en, this message translates to:
  /// **'Destiny profile'**
  String get destinyProfile;

  /// No description provided for @noviceExplorerTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Novice Explorer ✦'**
  String get noviceExplorerTitle;

  /// No description provided for @noviceExplorerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your stars are only beginning to align in Teyvat\'\'s sky.'**
  String get noviceExplorerSubtitle;

  /// No description provided for @noviceExplorerNeutralSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your journey is just beginning and your luck profile is still taking shape.'**
  String get noviceExplorerNeutralSubtitle;

  /// No description provided for @celestiaChosenTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Chosen by Celestia ✦'**
  String get celestiaChosenTitle;

  /// No description provided for @celestiaChosenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The Archons smile on your wishes. Your 50/50 rate and average pity defy the odds.'**
  String get celestiaChosenSubtitle;

  /// No description provided for @honoraryBennettTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Honorary Child of Bennett ✦'**
  String get honoraryBennettTitle;

  /// No description provided for @honoraryBennettSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your luck is legendary for the wrong reasons, but every victory becomes a feat worth celebrating.'**
  String get honoraryBennettSubtitle;

  /// No description provided for @fortunesFavoriteTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Fortune\'\'s Favorite ✦'**
  String get fortunesFavoriteTitle;

  /// No description provided for @fortunesFavoriteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your win rate and average pity defy the odds.'**
  String get fortunesFavoriteSubtitle;

  /// No description provided for @unshakenSpiritTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Unshaken Spirit ✦'**
  String get unshakenSpiritTitle;

  /// No description provided for @unshakenSpiritSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Luck has tested you, but every victory is still worth celebrating.'**
  String get unshakenSpiritSubtitle;

  /// No description provided for @earlyPityMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Early-Pity Master ✦'**
  String get earlyPityMasterTitle;

  /// No description provided for @earlyPityMasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'At least a third of your 5★ pulls arrived before soft pity. Fate bends toward you.'**
  String get earlyPityMasterSubtitle;

  /// No description provided for @hardPityVipTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Hard-Pity VIP ✦'**
  String get hardPityVipTitle;

  /// No description provided for @hardPityVipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have stared into the abyss of 84+ pulls. Morax\'\'s unwavering patience lives in your account.'**
  String get hardPityVipSubtitle;

  /// No description provided for @hardPityNeutralSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have endured 84+ pulls. Your patience is remarkable.'**
  String get hardPityNeutralSubtitle;

  /// No description provided for @destinyTravelerTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Traveler of Destiny ✦'**
  String get destinyTravelerTitle;

  /// No description provided for @destinyTravelerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your numbers reflect Teyvat\'\'s true balance: patience, perseverance and moments of glory.'**
  String get destinyTravelerSubtitle;

  /// No description provided for @fortuneVoyagerTitle.
  ///
  /// In en, this message translates to:
  /// **'✦ Voyager of Fortune ✦'**
  String get fortuneVoyagerTitle;

  /// No description provided for @fortuneVoyagerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your numbers reflect a true balance of patience, perseverance and moments of glory.'**
  String get fortuneVoyagerSubtitle;

  /// No description provided for @longestFiftyFiftyStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest 50/50 streak'**
  String get longestFiftyFiftyStreak;

  /// No description provided for @victoryCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} victories'**
  String victoryCount(int count);

  /// No description provided for @noStreak.
  ///
  /// In en, this message translates to:
  /// **'No streak'**
  String get noStreak;

  /// No description provided for @earlyPullRate.
  ///
  /// In en, this message translates to:
  /// **'Early-pull rate (before soft pity)'**
  String get earlyPullRate;

  /// No description provided for @percentageAndPulls.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% ({count} pulls)'**
  String percentageAndPulls(num percentage, int count);

  /// No description provided for @activeStreak.
  ///
  /// In en, this message translates to:
  /// **'Active streak'**
  String get activeStreak;

  /// No description provided for @consecutiveWins.
  ///
  /// In en, this message translates to:
  /// **'+{count} consecutive wins'**
  String consecutiveWins(int count);

  /// No description provided for @consecutiveLosses.
  ///
  /// In en, this message translates to:
  /// **'{count} consecutive losses'**
  String consecutiveLosses(int count);

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @yourFiftyFiftyNemesis.
  ///
  /// In en, this message translates to:
  /// **'Your 50/50 Nemesis'**
  String get yourFiftyFiftyNemesis;

  /// No description provided for @fiveStarSpook.
  ///
  /// In en, this message translates to:
  /// **'5★ spook'**
  String get fiveStarSpook;

  /// No description provided for @nemesisLosses.
  ///
  /// In en, this message translates to:
  /// **'They ruined {count} of your 50/50 pulls ({percentage}% of all losses).'**
  String nemesisLosses(int count, num percentage);

  /// No description provided for @noNemesis.
  ///
  /// In en, this message translates to:
  /// **'No nemesis!'**
  String get noNemesis;

  /// No description provided for @noNemesisExplanation.
  ///
  /// In en, this message translates to:
  /// **'You have no recorded 50/50 losses. The Archons are on your side.'**
  String get noNemesisExplanation;

  /// No description provided for @unofficialC20.
  ///
  /// In en, this message translates to:
  /// **'Your Unofficial C20'**
  String get unofficialC20;

  /// No description provided for @fourStarTop.
  ///
  /// In en, this message translates to:
  /// **'Top 4★'**
  String get fourStarTop;

  /// No description provided for @repeatedCharacterOverflow.
  ///
  /// In en, this message translates to:
  /// **'Obtained {count} times (+{overflow} copies above C6 converted into Starglitter).'**
  String repeatedCharacterOverflow(int count, int overflow);

  /// No description provided for @repeatedCharacterCount.
  ///
  /// In en, this message translates to:
  /// **'Obtained {count} times in your wish history.'**
  String repeatedCharacterCount(int count);

  /// No description provided for @notCrownedYet.
  ///
  /// In en, this message translates to:
  /// **'Not crowned yet'**
  String get notCrownedYet;

  /// No description provided for @notEnoughFourStarCharacters.
  ///
  /// In en, this message translates to:
  /// **'There are not enough 4★ records to determine your most loyal companion.'**
  String get notEnoughFourStarCharacters;

  /// No description provided for @recyclingKing.
  ///
  /// In en, this message translates to:
  /// **'King of Recycling'**
  String get recyclingKing;

  /// No description provided for @threeStarLeader.
  ///
  /// In en, this message translates to:
  /// **'3★ leader'**
  String get threeStarLeader;

  /// No description provided for @threeStarRefinements.
  ///
  /// In en, this message translates to:
  /// **'You obtained {count} copies—enough to refine an R5 weapon {refinements} times and equip an army!'**
  String threeStarRefinements(int count, int refinements);

  /// No description provided for @pristineInventory.
  ///
  /// In en, this message translates to:
  /// **'Pristine inventory'**
  String get pristineInventory;

  /// No description provided for @noThreeStarWeapons.
  ///
  /// In en, this message translates to:
  /// **'No 3★ weapons have been recorded yet.'**
  String get noThreeStarWeapons;

  /// No description provided for @faithfulAlly.
  ///
  /// In en, this message translates to:
  /// **'Your Faithful Ally'**
  String get faithfulAlly;

  /// No description provided for @fourStarWeapon.
  ///
  /// In en, this message translates to:
  /// **'4★ weapon'**
  String get fourStarWeapon;

  /// No description provided for @fourStarWeaponRefinements.
  ///
  /// In en, this message translates to:
  /// **'Obtained {count} times—enough for guaranteed R5 refinement {refinements} times!'**
  String fourStarWeaponRefinements(int count, int refinements);

  /// No description provided for @fourStarWeaponProgress.
  ///
  /// In en, this message translates to:
  /// **'Obtained {count, plural, =1{once} other{{count} times}}. On the way to your first R5.'**
  String fourStarWeaponProgress(int count);

  /// No description provided for @notForgedYet.
  ///
  /// In en, this message translates to:
  /// **'Not forged yet'**
  String get notForgedYet;

  /// No description provided for @notEnoughFourStarWeapons.
  ///
  /// In en, this message translates to:
  /// **'There are not enough 4★ weapon records.'**
  String get notEnoughFourStarWeapons;

  /// No description provided for @sacredHour.
  ///
  /// In en, this message translates to:
  /// **'Your Sacred Hour'**
  String get sacredHour;

  /// No description provided for @mysticHabits.
  ///
  /// In en, this message translates to:
  /// **'Mystic habits'**
  String get mysticHabits;

  /// No description provided for @hourSlotNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get hourSlotNoData;

  /// No description provided for @hourSlotOvernight.
  ///
  /// In en, this message translates to:
  /// **'Overnight (00:00–06:00)'**
  String get hourSlotOvernight;

  /// No description provided for @hourSlotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning (06:00–12:00)'**
  String get hourSlotMorning;

  /// No description provided for @hourSlotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon (12:00–18:00)'**
  String get hourSlotAfternoon;

  /// No description provided for @hourSlotEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening (18:00–24:00)'**
  String get hourSlotEvening;

  /// No description provided for @weekdayUnknown.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get weekdayUnknown;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @mysticHabitSummary.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% of your 5★ pulls arrived during this period. Your most generous day is {weekday}.'**
  String mysticHabitSummary(num percentage, String weekday);

  /// No description provided for @floodDay.
  ///
  /// In en, this message translates to:
  /// **'The Flood Day'**
  String get floodDay;

  /// No description provided for @recordSession.
  ///
  /// In en, this message translates to:
  /// **'Record session'**
  String get recordSession;

  /// No description provided for @floodDaySummary.
  ///
  /// In en, this message translates to:
  /// **'Your most intense session: {count} wishes in a single day.'**
  String floodDaySummary(int count);

  /// No description provided for @noMassiveSession.
  ///
  /// In en, this message translates to:
  /// **'No massive session'**
  String get noMassiveSession;

  /// No description provided for @noGroupedWishes.
  ///
  /// In en, this message translates to:
  /// **'There are not enough wishes grouped into one day yet.'**
  String get noGroupedWishes;

  /// No description provided for @teyvatWallet.
  ///
  /// In en, this message translates to:
  /// **'Teyvat Wallet'**
  String get teyvatWallet;

  /// No description provided for @astralExpressWallet.
  ///
  /// In en, this message translates to:
  /// **'Astral Express Wallet'**
  String get astralExpressWallet;

  /// No description provided for @newEriduWallet.
  ///
  /// In en, this message translates to:
  /// **'New Eridu Wallet'**
  String get newEriduWallet;

  /// No description provided for @realEconomy.
  ///
  /// In en, this message translates to:
  /// **'Real economy'**
  String get realEconomy;

  /// No description provided for @primogemName.
  ///
  /// In en, this message translates to:
  /// **'primogems'**
  String get primogemName;

  /// No description provided for @stellarJadeName.
  ///
  /// In en, this message translates to:
  /// **'Stellar Jade'**
  String get stellarJadeName;

  /// No description provided for @polychromeName.
  ///
  /// In en, this message translates to:
  /// **'Polychrome'**
  String get polychromeName;

  /// No description provided for @welkinMoonName.
  ///
  /// In en, this message translates to:
  /// **'Welkin Moons'**
  String get welkinMoonName;

  /// No description provided for @expressSupplyPassName.
  ///
  /// In en, this message translates to:
  /// **'Express Supply Passes'**
  String get expressSupplyPassName;

  /// No description provided for @interKnotMembershipName.
  ///
  /// In en, this message translates to:
  /// **'Inter-Knot Memberships'**
  String get interKnotMembershipName;

  /// No description provided for @gameCurrencyTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} {currency}'**
  String gameCurrencyTotal(String count, String currency);

  /// No description provided for @economyWithMonthlyPass.
  ///
  /// In en, this message translates to:
  /// **'Equivalent to {passes} {passName}. Your real cost per promotional 5★ is about {cost} {currency} ({pulls} pulls).'**
  String economyWithMonthlyPass(
    int passes,
    String passName,
    String cost,
    String currency,
    num pulls,
  );

  /// No description provided for @economyWithoutMonthlyPass.
  ///
  /// In en, this message translates to:
  /// **'Equivalent to {passes} {passName} invested in pulls.'**
  String economyWithoutMonthlyPass(int passes, String passName);

  /// No description provided for @primogemsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} primogems'**
  String primogemsTotal(String count);

  /// No description provided for @economyWithPromotional.
  ///
  /// In en, this message translates to:
  /// **'Equivalent to {welkins} Welkin Moons. Your real cost per promotional 5★ is about {cost} primogems ({pulls} wishes).'**
  String economyWithPromotional(int welkins, String cost, num pulls);

  /// No description provided for @economyWithoutPromotional.
  ///
  /// In en, this message translates to:
  /// **'Equivalent to {welkins} Welkin Moons invested in wishes.'**
  String economyWithoutPromotional(int welkins);

  /// No description provided for @chooseImportSource.
  ///
  /// In en, this message translates to:
  /// **'Choose where your Gachy data should come from'**
  String get chooseImportSource;

  /// No description provided for @syncFromGenshinDescription.
  ///
  /// In en, this message translates to:
  /// **'Read Wish History from the active game client cache. Nothing is uploaded.'**
  String get syncFromGenshinDescription;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @importUigfFile.
  ///
  /// In en, this message translates to:
  /// **'Import UIGF File'**
  String get importUigfFile;

  /// No description provided for @importUigfDescription.
  ///
  /// In en, this message translates to:
  /// **'Merge wishes from a compatible UIGF 4.2 JSON file after reviewing its contents.'**
  String get importUigfDescription;

  /// No description provided for @restoreFullArchive.
  ///
  /// In en, this message translates to:
  /// **'Restore Full Archive'**
  String get restoreFullArchive;

  /// No description provided for @restoreFullArchiveDescription.
  ///
  /// In en, this message translates to:
  /// **'Replace all local accounts, wishes, planner data and settings from a Gachy archive.'**
  String get restoreFullArchiveDescription;

  /// No description provided for @switchGenshinAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch Genshin account'**
  String get switchGenshinAccount;

  /// No description provided for @manageLocalProfiles.
  ///
  /// In en, this message translates to:
  /// **'Manage local profiles and switch active account data'**
  String get manageLocalProfiles;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove this profile and all of its local data'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes locally stored wish history, planner targets, resources and import history for “{label}” (UID {uid}).'**
  String deleteAccountWarning(String label, String uid);

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @serverAmerica.
  ///
  /// In en, this message translates to:
  /// **'America (UID 6xx)'**
  String get serverAmerica;

  /// No description provided for @serverEurope.
  ///
  /// In en, this message translates to:
  /// **'Europe (UID 7xx)'**
  String get serverEurope;

  /// No description provided for @serverAsia.
  ///
  /// In en, this message translates to:
  /// **'Asia (UID 8xx)'**
  String get serverAsia;

  /// No description provided for @serverTwHkMo.
  ///
  /// In en, this message translates to:
  /// **'TW/HK/MO (UID 9xx)'**
  String get serverTwHkMo;

  /// No description provided for @serverChinaOfficial.
  ///
  /// In en, this message translates to:
  /// **'Mainland China · Official (UID 1xx/2xx)'**
  String get serverChinaOfficial;

  /// No description provided for @serverChinaChannel.
  ///
  /// In en, this message translates to:
  /// **'Mainland China · Channel (UID 5xx)'**
  String get serverChinaChannel;

  /// No description provided for @addNewAccountProfile.
  ///
  /// In en, this message translates to:
  /// **'Add new account profile'**
  String get addNewAccountProfile;

  /// No description provided for @addAccountFromGenshin.
  ///
  /// In en, this message translates to:
  /// **'Add a Genshin account'**
  String get addAccountFromGenshin;

  /// No description provided for @addAccountFromGenshinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gachy detects the UID and server from the newest Wish History session'**
  String get addAccountFromGenshinSubtitle;

  /// No description provided for @prepareNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Prepare the account you want to add'**
  String get prepareNewAccount;

  /// No description provided for @prepareNewAccountSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Open Genshin Impact with the other account.\n2. Open Wishes.\n3. Open Wish History and wait until it loads.\n4. Return here and let Gachy detect, add and synchronize it.'**
  String get prepareNewAccountSteps;

  /// No description provided for @detectAndAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Detect and add account'**
  String get detectAndAddAccount;

  /// No description provided for @accountIdentityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Gachy could not identify a UID in the newest Wish History session. Open the other account’s Wish History, make sure it contains at least one wish, then try again.'**
  String get accountIdentityUnavailable;

  /// No description provided for @selectedAccountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The newest Wish History belongs to another account. Use Add account to import it, or reopen Wish History on the selected account.'**
  String get selectedAccountUnavailable;

  /// No description provided for @accountAddedAndSelected.
  ///
  /// In en, this message translates to:
  /// **'UID {uid} is ready and selected'**
  String accountAddedAndSelected(String uid);

  /// No description provided for @deleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get deleteProfile;

  /// No description provided for @accountUidAndServer.
  ///
  /// In en, this message translates to:
  /// **'UID: {uid} • {server}'**
  String accountUidAndServer(String uid, String server);

  /// No description provided for @createManualSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Create manual snapshot'**
  String get createManualSnapshot;

  /// No description provided for @createManualSnapshotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a verified point-in-time copy of your local database'**
  String get createManualSnapshotSubtitle;

  /// No description provided for @snapshotDescription.
  ///
  /// In en, this message translates to:
  /// **'Snapshot description or note'**
  String get snapshotDescription;

  /// No description provided for @snapshotDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Before a pulling session'**
  String get snapshotDescriptionHint;

  /// No description provided for @snapshotCreatedVerified.
  ///
  /// In en, this message translates to:
  /// **'Local snapshot created and verified'**
  String get snapshotCreatedVerified;

  /// No description provided for @snapshotFailed.
  ///
  /// In en, this message translates to:
  /// **'Snapshot failed: {error}'**
  String snapshotFailed(String error);

  /// No description provided for @noAccountAvailableToExport.
  ///
  /// In en, this message translates to:
  /// **'No account is available to export.'**
  String get noAccountAvailableToExport;

  /// No description provided for @uigfExported.
  ///
  /// In en, this message translates to:
  /// **'UIGF 4.2 exported to {path} ({count} wishes)'**
  String uigfExported(String path, int count);

  /// No description provided for @uigfExportFailed.
  ///
  /// In en, this message translates to:
  /// **'UIGF export failed: {error}'**
  String uigfExportFailed(String error);

  /// No description provided for @fullArchiveExported.
  ///
  /// In en, this message translates to:
  /// **'Full archive exported and verified at {path}'**
  String fullArchiveExported(String path);

  /// No description provided for @archiveExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Archive export failed: {error}'**
  String archiveExportFailed(String error);

  /// No description provided for @snapshotRestored.
  ///
  /// In en, this message translates to:
  /// **'Database restored from the snapshot'**
  String get snapshotRestored;

  /// No description provided for @snapshotRemoved.
  ///
  /// In en, this message translates to:
  /// **'Snapshot file removed'**
  String get snapshotRemoved;

  /// No description provided for @snapshotRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove snapshot: {error}'**
  String snapshotRemoveFailed(String error);

  /// No description provided for @standardFormatsAndUigf.
  ///
  /// In en, this message translates to:
  /// **'Standard formats and UIGF transfer'**
  String get standardFormatsAndUigf;

  /// No description provided for @uigfStandard.
  ///
  /// In en, this message translates to:
  /// **'UIGF v4.2 standard'**
  String get uigfStandard;

  /// No description provided for @uigfTransferDescription.
  ///
  /// In en, this message translates to:
  /// **'Interoperable wish migration using Uniformed Interchangeable GachaLog Format v4.2 • uigf.org'**
  String get uigfTransferDescription;

  /// No description provided for @openUigfStandard.
  ///
  /// In en, this message translates to:
  /// **'Open the UIGF 4.2 specification'**
  String get openUigfStandard;

  /// No description provided for @couldNotOpenUigfStandard.
  ///
  /// In en, this message translates to:
  /// **'Could not open the UIGF specification.'**
  String get couldNotOpenUigfStandard;

  /// No description provided for @exportUigf.
  ///
  /// In en, this message translates to:
  /// **'Export UIGF 4.2'**
  String get exportUigf;

  /// No description provided for @wishTrackerFullArchive.
  ///
  /// In en, this message translates to:
  /// **'Gachy full companion archive (.json)'**
  String get wishTrackerFullArchive;

  /// No description provided for @fullArchiveContents.
  ///
  /// In en, this message translates to:
  /// **'Includes wishes, account profiles, planner targets and local settings'**
  String get fullArchiveContents;

  /// No description provided for @exportFullArchive.
  ///
  /// In en, this message translates to:
  /// **'Export full archive'**
  String get exportFullArchive;

  /// No description provided for @localSqliteSnapshots.
  ///
  /// In en, this message translates to:
  /// **'Local SQLite snapshots'**
  String get localSqliteSnapshots;

  /// No description provided for @localSnapshotsDescription.
  ///
  /// In en, this message translates to:
  /// **'Latest verified daily import, previous daily/session baseline, and snapshots you create manually'**
  String get localSnapshotsDescription;

  /// No description provided for @deleteSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Delete snapshot'**
  String get deleteSnapshot;

  /// No description provided for @automaticSafetyCopy.
  ///
  /// In en, this message translates to:
  /// **'Automatic safety copy'**
  String get automaticSafetyCopy;

  /// No description provided for @snapshotSummary.
  ///
  /// In en, this message translates to:
  /// **'{note} • {wishes} wishes across {accounts} profiles ({size})'**
  String snapshotSummary(String note, int wishes, int accounts, String size);

  /// No description provided for @backupTypeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic snapshot'**
  String get backupTypeAutomatic;

  /// No description provided for @backupTypeBeforeImport.
  ///
  /// In en, this message translates to:
  /// **'Pre-import snapshot'**
  String get backupTypeBeforeImport;

  /// No description provided for @backupTypeAfterImport.
  ///
  /// In en, this message translates to:
  /// **'Confirmed post-import backup'**
  String get backupTypeAfterImport;

  /// No description provided for @backupTypeBeforeRestore.
  ///
  /// In en, this message translates to:
  /// **'Pre-restore safety copy'**
  String get backupTypeBeforeRestore;

  /// No description provided for @backupTypeManual.
  ///
  /// In en, this message translates to:
  /// **'Manual local backup'**
  String get backupTypeManual;

  /// No description provided for @backupTypeCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get backupTypeCloud;

  /// No description provided for @sqliteDatabaseEngine.
  ///
  /// In en, this message translates to:
  /// **'SQLite database engine'**
  String get sqliteDatabaseEngine;

  /// No description provided for @sqliteTruthSource.
  ///
  /// In en, this message translates to:
  /// **'Local source of truth with integrity checks and WAL journal'**
  String get sqliteTruthSource;

  /// No description provided for @databaseHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get databaseHealthy;

  /// No description provided for @databaseChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get databaseChecking;

  /// No description provided for @databaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get databaseUnavailable;

  /// No description provided for @databaseMetric.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get databaseMetric;

  /// No description provided for @accountsMetric.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsMetric;

  /// No description provided for @totalWishesMetric.
  ///
  /// In en, this message translates to:
  /// **'Total wishes'**
  String get totalWishesMetric;

  /// No description provided for @databaseHealthReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read database health metrics'**
  String get databaseHealthReadFailed;

  /// No description provided for @uigfImportPreview.
  ///
  /// In en, this message translates to:
  /// **'Import Preview (UIGF 4.2)'**
  String get uigfImportPreview;

  /// No description provided for @reviewIncomingWishes.
  ///
  /// In en, this message translates to:
  /// **'Review incoming wishes before merging them into the local database'**
  String get reviewIncomingWishes;

  /// No description provided for @accountInFile.
  ///
  /// In en, this message translates to:
  /// **'Account in file: UID {uid}'**
  String accountInFile(String uid);

  /// No description provided for @accountsFoundChoose.
  ///
  /// In en, this message translates to:
  /// **'{count} accounts found — choose which ones to merge'**
  String accountsFoundChoose(int count);

  /// No description provided for @totalRecordsInFile.
  ///
  /// In en, this message translates to:
  /// **'Total records detected in file'**
  String get totalRecordsInFile;

  /// No description provided for @newWishesToImport.
  ///
  /// In en, this message translates to:
  /// **'New unrecorded wishes to import'**
  String get newWishesToImport;

  /// No description provided for @duplicatesInDatabase.
  ///
  /// In en, this message translates to:
  /// **'Exact duplicates already in database'**
  String get duplicatesInDatabase;

  /// No description provided for @potentialConflicts.
  ///
  /// In en, this message translates to:
  /// **'Potential content conflicts'**
  String get potentialConflicts;

  /// No description provided for @nothingNewToImport.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to import'**
  String get nothingNewToImport;

  /// No description provided for @selectAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Select an account'**
  String get selectAnAccount;

  /// No description provided for @mergeWishes.
  ///
  /// In en, this message translates to:
  /// **'Merge {count} Wishes'**
  String mergeWishes(int count);

  /// No description provided for @mergeSelectedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Merge Selected Accounts'**
  String get mergeSelectedAccounts;

  /// No description provided for @databaseDirectoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Database folder: {path}'**
  String databaseDirectoryMessage(String path);

  /// No description provided for @storageFootprintDescription.
  ///
  /// In en, this message translates to:
  /// **'Combined size of the database, WAL journal and shared-memory file'**
  String get storageFootprintDescription;

  /// No description provided for @calculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get calculating;

  /// No description provided for @purgeTemporaryCache.
  ///
  /// In en, this message translates to:
  /// **'Clear image cache'**
  String get purgeTemporaryCache;

  /// No description provided for @purgeTemporaryCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'Delete downloaded character and weapon artwork. Images are downloaded again when needed.'**
  String get purgeTemporaryCacheDescription;

  /// No description provided for @purgeCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get purgeCache;

  /// No description provided for @imageCacheRemoved.
  ///
  /// In en, this message translates to:
  /// **'Downloaded image cache removed'**
  String get imageCacheRemoved;

  /// No description provided for @visualAssetIndex.
  ///
  /// In en, this message translates to:
  /// **'Visual asset index'**
  String get visualAssetIndex;

  /// No description provided for @visualIndexWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the first automatic update'**
  String get visualIndexWaiting;

  /// No description provided for @visualIndexUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} indexed items • updated {date}'**
  String visualIndexUpdated(int count, String date);

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get updating;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @copiesRetained.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 copy} other{{count} copies}}'**
  String copiesRetained(int count);

  /// No description provided for @unlimitedSnapshots.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimitedSnapshots;

  /// No description provided for @manualSnapshotTrigger.
  ///
  /// In en, this message translates to:
  /// **'Manual recovery point'**
  String get manualSnapshotTrigger;

  /// No description provided for @manualSnapshotTriggerDescription.
  ///
  /// In en, this message translates to:
  /// **'Create an immediate verified snapshot of the complete local database'**
  String get manualSnapshotTriggerDescription;

  /// No description provided for @settingsSnapshotNote.
  ///
  /// In en, this message translates to:
  /// **'Snapshot from Settings'**
  String get settingsSnapshotNote;

  /// No description provided for @manualSnapshotCreated.
  ///
  /// In en, this message translates to:
  /// **'Manual recovery point created and verified'**
  String get manualSnapshotCreated;

  /// No description provided for @sqliteIntegrityCheck.
  ///
  /// In en, this message translates to:
  /// **'SQLite integrity check'**
  String get sqliteIntegrityCheck;

  /// No description provided for @sqliteIntegrityDescription.
  ///
  /// In en, this message translates to:
  /// **'Verify every table and index for database corruption'**
  String get sqliteIntegrityDescription;

  /// No description provided for @databaseNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'The local database is not available.'**
  String get databaseNotAvailable;

  /// No description provided for @integrityUnexpectedStatus.
  ///
  /// In en, this message translates to:
  /// **'Integrity check returned {status}'**
  String integrityUnexpectedStatus(String status);

  /// No description provided for @databaseIntegrityVerified.
  ///
  /// In en, this message translates to:
  /// **'Database integrity verified: {status}'**
  String databaseIntegrityVerified(String status);

  /// No description provided for @integrityCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Integrity check failed: {error}'**
  String integrityCheckFailed(String error);

  /// No description provided for @vacuumDatabaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Compact SQLite database'**
  String get vacuumDatabaseTitle;

  /// No description provided for @vacuumDatabaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Reclaim unused pages and compact local storage'**
  String get vacuumDatabaseDescription;

  /// No description provided for @databaseCompacted.
  ///
  /// In en, this message translates to:
  /// **'SQLite database compacted successfully'**
  String get databaseCompacted;

  /// No description provided for @databaseCompactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Database compaction failed: {error}'**
  String databaseCompactionFailed(String error);

  /// No description provided for @radianceCalculationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Show evidence-aware Capturing Radiance estimates and confirmation prompts'**
  String get radianceCalculationsDescription;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'{subtitle} • Version {version}'**
  String appVersionLabel(String subtitle, String version);

  /// No description provided for @genshinDesktopCompanion.
  ///
  /// In en, this message translates to:
  /// **'HoYoverse gacha history companion'**
  String get genshinDesktopCompanion;

  /// No description provided for @desktopPackage.
  ///
  /// In en, this message translates to:
  /// **'Windows desktop / MSIX'**
  String get desktopPackage;

  /// No description provided for @licenseAndOpenSource.
  ///
  /// In en, this message translates to:
  /// **'License and open source'**
  String get licenseAndOpenSource;

  /// No description provided for @licenseDescription.
  ///
  /// In en, this message translates to:
  /// **'MIT License • no proprietary analytics SDKs'**
  String get licenseDescription;

  /// No description provided for @licenseLegalese.
  ///
  /// In en, this message translates to:
  /// **'Unofficial companion for Genshin Impact, Honkai: Star Rail, and Zenless Zone Zero. Not affiliated with or endorsed by HoYoverse.'**
  String get licenseLegalese;

  /// No description provided for @mitLicense.
  ///
  /// In en, this message translates to:
  /// **'MIT License'**
  String get mitLicense;

  /// No description provided for @localFirstPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Local-first privacy'**
  String get localFirstPrivacy;

  /// No description provided for @privacyPromise.
  ///
  /// In en, this message translates to:
  /// **'Gachy never stores or logs your HoYoverse authentication key. It is used only during import and discarded immediately afterward.'**
  String get privacyPromise;

  /// No description provided for @privacyArchitecture.
  ///
  /// In en, this message translates to:
  /// **'Your account. Your data. Your computer. No custom backend or remote Gachy account; your local SQLite database is the source of truth.'**
  String get privacyArchitecture;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Use Windows language'**
  String get systemLanguage;

  /// No description provided for @englishLanguage.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @spanishLanguage.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanishLanguage;

  /// No description provided for @automaticWishImport.
  ///
  /// In en, this message translates to:
  /// **'Automatic Wish History import'**
  String get automaticWishImport;

  /// No description provided for @automaticWishImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Private local extraction from the active Genshin client cache'**
  String get automaticWishImportSubtitle;

  /// No description provided for @gameClientDetection.
  ///
  /// In en, this message translates to:
  /// **'Game client detection'**
  String get gameClientDetection;

  /// No description provided for @genshinInstallationDetected.
  ///
  /// In en, this message translates to:
  /// **'Genshin Impact installation detected'**
  String get genshinInstallationDetected;

  /// No description provided for @searchingGenshinInstallation.
  ///
  /// In en, this message translates to:
  /// **'Searching for a Genshin Impact installation…'**
  String get searchingGenshinInstallation;

  /// No description provided for @gameRunning.
  ///
  /// In en, this message translates to:
  /// **'Game running ({process})'**
  String gameRunning(String process);

  /// No description provided for @gameNotRunningCacheWorks.
  ///
  /// In en, this message translates to:
  /// **'Game is closed; a valid saved cache can still be synchronized'**
  String get gameNotRunningCacheWorks;

  /// No description provided for @wishCacheReady.
  ///
  /// In en, this message translates to:
  /// **'Wish History cache is ready'**
  String get wishCacheReady;

  /// No description provided for @wishCacheNotReady.
  ///
  /// In en, this message translates to:
  /// **'Wish History cache is not ready'**
  String get wishCacheNotReady;

  /// No description provided for @prepareWishHistory.
  ///
  /// In en, this message translates to:
  /// **'Refresh the Wish History cache'**
  String get prepareWishHistory;

  /// No description provided for @prepareWishHistorySteps.
  ///
  /// In en, this message translates to:
  /// **'1. Start Genshin Impact.\n2. Open the Wish menu with F3.\n3. Open History in the lower-left corner.\n4. Return here and select Check again.'**
  String get prepareWishHistorySteps;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @importInProgress.
  ///
  /// In en, this message translates to:
  /// **'Import in progress'**
  String get importInProgress;

  /// No description provided for @importingWishes.
  ///
  /// In en, this message translates to:
  /// **'Importing wishes from HoYoverse…'**
  String get importingWishes;

  /// No description provided for @progressReadingCache.
  ///
  /// In en, this message translates to:
  /// **'Reading the local cache and validating the saved session…'**
  String get progressReadingCache;

  /// No description provided for @progressConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting securely to HoYoverse…'**
  String get progressConnecting;

  /// No description provided for @progressDownloading.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing {banner}: {pages} pages checked, {items} wishes found'**
  String progressDownloading(String banner, int pages, int items);

  /// No description provided for @progressSaving.
  ///
  /// In en, this message translates to:
  /// **'Deduplicating and committing verified wishes to the local database…'**
  String get progressSaving;

  /// No description provided for @progressBackingUp.
  ///
  /// In en, this message translates to:
  /// **'Verifying the database and creating the recovery snapshot…'**
  String get progressBackingUp;

  /// No description provided for @progressCompleted.
  ///
  /// In en, this message translates to:
  /// **'Synchronization completed and saved locally'**
  String get progressCompleted;

  /// No description provided for @progressGeneric.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing wish history…'**
  String get progressGeneric;

  /// No description provided for @itemsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String itemsFound(int count);

  /// No description provided for @stepReadCache.
  ///
  /// In en, this message translates to:
  /// **'Read local cache and session'**
  String get stepReadCache;

  /// No description provided for @stepConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect to HoYoverse'**
  String get stepConnect;

  /// No description provided for @stepDownload.
  ///
  /// In en, this message translates to:
  /// **'Download only the required history pages'**
  String get stepDownload;

  /// No description provided for @stepSave.
  ///
  /// In en, this message translates to:
  /// **'Deduplicate and save to SQLite'**
  String get stepSave;

  /// No description provided for @doNotCloseApplication.
  ///
  /// In en, this message translates to:
  /// **'Keep Gachy open until synchronization finishes'**
  String get doNotCloseApplication;

  /// No description provided for @cancelImport.
  ///
  /// In en, this message translates to:
  /// **'Cancel import'**
  String get cancelImport;

  /// No description provided for @importCompleted.
  ///
  /// In en, this message translates to:
  /// **'Import completed successfully'**
  String get importCompleted;

  /// No description provided for @targetAccountSummary.
  ///
  /// In en, this message translates to:
  /// **'Target account: UID {uid} ({server})'**
  String targetAccountSummary(String uid, String server);

  /// No description provided for @pityUpdatedAuthDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Pity calculations updated; the temporary authentication reference was discarded'**
  String get pityUpdatedAuthDiscarded;

  /// No description provided for @targetAccount.
  ///
  /// In en, this message translates to:
  /// **'Target account'**
  String get targetAccount;

  /// No description provided for @wishesValue.
  ///
  /// In en, this message translates to:
  /// **'{count} wishes'**
  String wishesValue(int count);

  /// No description provided for @newWishesValue.
  ///
  /// In en, this message translates to:
  /// **'+{count} new'**
  String newWishesValue(int count);

  /// No description provided for @duplicatesValue.
  ///
  /// In en, this message translates to:
  /// **'{count} duplicates'**
  String duplicatesValue(int count);

  /// No description provided for @pagesValue.
  ///
  /// In en, this message translates to:
  /// **'{count} pages'**
  String pagesValue(int count);

  /// No description provided for @totalRecordsScanned.
  ///
  /// In en, this message translates to:
  /// **'Total records scanned'**
  String get totalRecordsScanned;

  /// No description provided for @newUnrecordedWishes.
  ///
  /// In en, this message translates to:
  /// **'New unrecorded wishes'**
  String get newUnrecordedWishes;

  /// No description provided for @alreadyInLocalDatabase.
  ///
  /// In en, this message translates to:
  /// **'Already in the local database'**
  String get alreadyInLocalDatabase;

  /// No description provided for @remotePagesRequested.
  ///
  /// In en, this message translates to:
  /// **'Remote pages requested'**
  String get remotePagesRequested;

  /// No description provided for @fastIncrementalBanners.
  ///
  /// In en, this message translates to:
  /// **'Banners synchronized incrementally'**
  String get fastIncrementalBanners;

  /// No description provided for @olderWishesPreserved.
  ///
  /// In en, this message translates to:
  /// **'Older wishes preserved locally'**
  String get olderWishesPreserved;

  /// No description provided for @historicalGapsNeedRepair.
  ///
  /// In en, this message translates to:
  /// **'Historical gaps needing a backup import'**
  String get historicalGapsNeedRepair;

  /// No description provided for @dataConflictsDetected.
  ///
  /// In en, this message translates to:
  /// **'Data conflicts detected'**
  String get dataConflictsDetected;

  /// No description provided for @conflictsValue.
  ///
  /// In en, this message translates to:
  /// **'{count} conflicts'**
  String conflictsValue(int count);

  /// No description provided for @authkeyDiscardedExplanation.
  ///
  /// In en, this message translates to:
  /// **'The authkey was used only for this import. It was never persisted or logged and its reference has been discarded.'**
  String get authkeyDiscardedExplanation;

  /// No description provided for @viewInHistory.
  ///
  /// In en, this message translates to:
  /// **'View in History'**
  String get viewInHistory;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get importFailed;

  /// No description provided for @genericImportError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred during import.'**
  String get genericImportError;

  /// No description provided for @hideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get hideDetails;

  /// No description provided for @technicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get technicalDetails;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @gameStatusCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check the Genshin client status.'**
  String get gameStatusCheckFailed;

  /// No description provided for @expiredWishLink.
  ///
  /// In en, this message translates to:
  /// **'The saved Wish History session expired. Open Wish History once inside Genshin, then try again.'**
  String get expiredWishLink;

  /// No description provided for @invalidWishLink.
  ///
  /// In en, this message translates to:
  /// **'The saved Wish History session is invalid. Open Wish History once inside Genshin, then try again.'**
  String get invalidWishLink;

  /// No description provided for @wishCacheNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'No Genshin Wish History cache was found. Open the Wish menu with F3, open History, then try again.'**
  String get wishCacheNotFoundError;

  /// No description provided for @hoyoverseRateLimited.
  ///
  /// In en, this message translates to:
  /// **'HoYoverse temporarily limited requests. Wait a moment and try again.'**
  String get hoyoverseRateLimited;

  /// No description provided for @localDatabaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The local database is unavailable.'**
  String get localDatabaseUnavailable;

  /// No description provided for @invalidUigfDocument.
  ///
  /// In en, this message translates to:
  /// **'The file is not a valid UIGF 4.2 document.'**
  String get invalidUigfDocument;

  /// No description provided for @uigfValidationIssue.
  ///
  /// In en, this message translates to:
  /// **'UIGF validation error {code} at {path}'**
  String uigfValidationIssue(String code, String path);

  /// No description provided for @importOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'The import could not be completed.'**
  String get importOperationFailed;

  /// No description provided for @uigfImportSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {inserted} wishes; {duplicates} duplicates and {conflicts} conflicts'**
  String uigfImportSummary(int inserted, int duplicates, int conflicts);

  /// No description provided for @uigfImportFailed.
  ///
  /// In en, this message translates to:
  /// **'UIGF import failed: {error}'**
  String uigfImportFailed(String error);

  /// No description provided for @couldNotImportUigf.
  ///
  /// In en, this message translates to:
  /// **'Could not import the UIGF file: {error}'**
  String couldNotImportUigf(String error);

  /// No description provided for @fullRestoreReplacesData.
  ///
  /// In en, this message translates to:
  /// **'This replaces local accounts, wishes, resources, planner data and settings.'**
  String get fullRestoreReplacesData;

  /// No description provided for @invalidArchive.
  ///
  /// In en, this message translates to:
  /// **'The archive is invalid or incompatible with this version of Gachy.'**
  String get invalidArchive;

  /// No description provided for @fullArchiveRestored.
  ///
  /// In en, this message translates to:
  /// **'Full archive restored successfully'**
  String get fullArchiveRestored;

  /// No description provided for @archiveRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Archive restore failed: {error}'**
  String archiveRestoreFailed(String error);

  /// No description provided for @restoreSafetyExplanation.
  ///
  /// In en, this message translates to:
  /// **'A verified safety snapshot will be created before restoring “{filename}”. Keep Gachy open until restoration finishes.'**
  String restoreSafetyExplanation(String filename);

  /// No description provided for @restoringArchive.
  ///
  /// In en, this message translates to:
  /// **'Restoring archive'**
  String get restoringArchive;

  /// No description provided for @restoreArchive.
  ///
  /// In en, this message translates to:
  /// **'Restore archive'**
  String get restoreArchive;

  /// No description provided for @databaseInitializationFailed.
  ///
  /// In en, this message translates to:
  /// **'Database initialization failed'**
  String get databaseInitializationFailed;

  /// No description provided for @databaseOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Gachy could not open its local storage.'**
  String get databaseOpenFailed;

  /// No description provided for @databaseDataSafeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your local history and files were not deleted. File permissions, low disk space or another process using the database may be responsible.'**
  String get databaseDataSafeExplanation;

  /// No description provided for @openDataFolder.
  ///
  /// In en, this message translates to:
  /// **'Open data folder'**
  String get openDataFolder;

  /// No description provided for @retryDatabase.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryDatabase;

  /// No description provided for @openedSnapshotManager.
  ///
  /// In en, this message translates to:
  /// **'Opened the recovery-point manager in Data & Backup'**
  String get openedSnapshotManager;

  /// No description provided for @openedExportManager.
  ///
  /// In en, this message translates to:
  /// **'Opened Data & Backup for export'**
  String get openedExportManager;

  /// No description provided for @historyGapsToast.
  ///
  /// In en, this message translates to:
  /// **'{count} historical wishes are missing locally and no longer available remotely. Import a backup to repair them.'**
  String historyGapsToast(int count);

  /// No description provided for @newWishesImportedToast.
  ///
  /// In en, this message translates to:
  /// **'{count} new wishes imported into the local database'**
  String newWishesImportedToast(int count);

  /// No description provided for @wishesUpToDateToast.
  ///
  /// In en, this message translates to:
  /// **'Wish History is up to date in the local database'**
  String get wishesUpToDateToast;

  /// No description provided for @closeWithEscape.
  ///
  /// In en, this message translates to:
  /// **'Close (Esc)'**
  String get closeWithEscape;

  /// No description provided for @unowned.
  ///
  /// In en, this message translates to:
  /// **'Unowned'**
  String get unowned;

  /// No description provided for @copyTransition.
  ///
  /// In en, this message translates to:
  /// **'{current} → {desired} ({copies})'**
  String copyTransition(String current, String desired, String copies);

  /// No description provided for @plannerSafeTitle.
  ///
  /// In en, this message translates to:
  /// **'Protected in the modeled worst case'**
  String get plannerSafeTitle;

  /// No description provided for @plannerSafeDescription.
  ///
  /// In en, this message translates to:
  /// **'The configured reserves and enabled income sources cover this target without endangering earlier hard locks.'**
  String get plannerSafeDescription;

  /// No description provided for @plannerRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Covered only in favorable scenarios'**
  String get plannerRiskTitle;

  /// No description provided for @plannerRiskDescription.
  ///
  /// In en, this message translates to:
  /// **'The expected scenario fits, but the modeled worst case is short by {count} wishes.'**
  String plannerRiskDescription(int count);

  /// No description provided for @plannerOneShotTitle.
  ///
  /// In en, this message translates to:
  /// **'One limited 50/50 attempt'**
  String get plannerOneShotTitle;

  /// No description provided for @plannerOneShotDescription.
  ///
  /// In en, this message translates to:
  /// **'Spending is capped at {count} wishes so later hard-lock targets remain protected.'**
  String plannerOneShotDescription(int count);

  /// No description provided for @plannerInsufficientTitle.
  ///
  /// In en, this message translates to:
  /// **'Insufficient budget'**
  String get plannerInsufficientTitle;

  /// No description provided for @plannerInsufficientDescription.
  ///
  /// In en, this message translates to:
  /// **'The plan is short by {worst} wishes for the worst case and {expected} for the expected scenario.'**
  String plannerInsufficientDescription(int worst, int expected);

  /// No description provided for @plannerInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid target chronology'**
  String get plannerInvalidTitle;

  /// No description provided for @plannerInvalidDescription.
  ///
  /// In en, this message translates to:
  /// **'A target has expired or the dates conflict with the queue order. Edit the dates or reorder the targets.'**
  String get plannerInvalidDescription;

  /// No description provided for @plannerNoTargets.
  ///
  /// In en, this message translates to:
  /// **'No targets in the queue'**
  String get plannerNoTargets;

  /// No description provided for @plannerQueueSafe.
  ///
  /// In en, this message translates to:
  /// **'The entire queue is protected in the modeled worst case'**
  String get plannerQueueSafe;

  /// No description provided for @plannerQueueExpected.
  ///
  /// In en, this message translates to:
  /// **'The queue fits the expected scenario but remains exposed to bad luck'**
  String get plannerQueueExpected;

  /// No description provided for @plannerQueueInsufficient.
  ///
  /// In en, this message translates to:
  /// **'The available budget does not cover the complete queue'**
  String get plannerQueueInsufficient;

  /// No description provided for @incomeFrequencyDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get incomeFrequencyDaily;

  /// No description provided for @incomeFrequencyPatch.
  ///
  /// In en, this message translates to:
  /// **'Per 6-week version'**
  String get incomeFrequencyPatch;

  /// No description provided for @incomeFrequencyOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get incomeFrequencyOneTime;

  /// No description provided for @incomeConfidenceManual.
  ///
  /// In en, this message translates to:
  /// **'Fixed / manual'**
  String get incomeConfidenceManual;

  /// No description provided for @incomeConfidenceRecurring.
  ///
  /// In en, this message translates to:
  /// **'User-enabled recurring'**
  String get incomeConfidenceRecurring;

  /// No description provided for @incomeConfidenceEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get incomeConfidenceEstimated;

  /// No description provided for @accountSwitchTooltip.
  ///
  /// In en, this message translates to:
  /// **'{name}\nUID: {uid} ({server})\nSelect to switch account'**
  String accountSwitchTooltip(String name, String uid, String server);

  /// No description provided for @timelineWishTooltip.
  ///
  /// In en, this message translates to:
  /// **'{name}\nBanner: {banner}\nDate: {date}\nPity: {pity}\nOutcome: {outcome}'**
  String timelineWishTooltip(
    String name,
    String banner,
    String date,
    int pity,
    String outcome,
  );

  /// No description provided for @editTarget.
  ///
  /// In en, this message translates to:
  /// **'Edit target'**
  String get editTarget;

  /// No description provided for @editIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit income source'**
  String get editIncome;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income source'**
  String get addIncome;

  /// No description provided for @incomeName.
  ///
  /// In en, this message translates to:
  /// **'Income name'**
  String get incomeName;

  /// No description provided for @incomeAmount.
  ///
  /// In en, this message translates to:
  /// **'Primogems per payment'**
  String get incomeAmount;

  /// No description provided for @incomeFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get incomeFrequency;

  /// No description provided for @incomeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Include in projections'**
  String get incomeEnabled;

  /// No description provided for @incomeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No income sources yet. Add a source or start from a template.'**
  String get incomeEmpty;

  /// No description provided for @incomeTemplate.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get incomeTemplate;

  /// No description provided for @incomeDailyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Daily commissions'**
  String get incomeDailyTemplate;

  /// No description provided for @incomeSubscriptionTemplate.
  ///
  /// In en, this message translates to:
  /// **'Daily subscription income'**
  String get incomeSubscriptionTemplate;

  /// No description provided for @incomeEventTemplate.
  ///
  /// In en, this message translates to:
  /// **'One-time event reward'**
  String get incomeEventTemplate;

  /// No description provided for @incomeCustomTemplate.
  ///
  /// In en, this message translates to:
  /// **'Custom source'**
  String get incomeCustomTemplate;

  /// No description provided for @incomeTimingExplanation.
  ///
  /// In en, this message translates to:
  /// **'Daily payments accrue after each full day from the start. Patch estimates accrue after each full 42-day period. A one-time payment arrives on its start date.'**
  String get incomeTimingExplanation;

  /// No description provided for @plannerDateMode.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get plannerDateMode;

  /// No description provided for @plannerManualDates.
  ///
  /// In en, this message translates to:
  /// **'Manual dates'**
  String get plannerManualDates;

  /// No description provided for @plannerOfficialDates.
  ///
  /// In en, this message translates to:
  /// **'Known banner dates'**
  String get plannerOfficialDates;

  /// No description provided for @plannerBannerSelection.
  ///
  /// In en, this message translates to:
  /// **'Banner and featured item'**
  String get plannerBannerSelection;

  /// No description provided for @plannerBannerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No matching upcoming banners. You can enter manual dates.'**
  String get plannerBannerUnavailable;

  /// No description provided for @plannerStartDate.
  ///
  /// In en, this message translates to:
  /// **'Available from (local time)'**
  String get plannerStartDate;

  /// No description provided for @plannerEndDate.
  ///
  /// In en, this message translates to:
  /// **'Deadline (local time)'**
  String get plannerEndDate;

  /// No description provided for @incomeStartDate.
  ///
  /// In en, this message translates to:
  /// **'First period starts / payment date (local time)'**
  String get incomeStartDate;

  /// No description provided for @incomeEndDate.
  ///
  /// In en, this message translates to:
  /// **'Income ends (local time)'**
  String get incomeEndDate;

  /// No description provided for @plannerValidationName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get plannerValidationName;

  /// No description provided for @plannerValidationCopies.
  ///
  /// In en, this message translates to:
  /// **'Choose a higher ownership goal. A single attempt can target only one additional copy.'**
  String get plannerValidationCopies;

  /// No description provided for @plannerValidationDates.
  ///
  /// In en, this message translates to:
  /// **'The end must not precede the start.'**
  String get plannerValidationDates;

  /// No description provided for @plannerValidationExpired.
  ///
  /// In en, this message translates to:
  /// **'This target has expired. Choose a future deadline.'**
  String get plannerValidationExpired;

  /// No description provided for @plannerValidationIdentity.
  ///
  /// In en, this message translates to:
  /// **'Select a known banner and its featured item.'**
  String get plannerValidationIdentity;

  /// No description provided for @plannerValidationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive whole number.'**
  String get plannerValidationAmount;

  /// No description provided for @plannerSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the change. Please try again.'**
  String get plannerSaveFailed;

  /// No description provided for @plannerExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired — edit dates'**
  String get plannerExpired;

  /// No description provided for @plannerManualIdentityNotice.
  ///
  /// In en, this message translates to:
  /// **'Manual targets use your chosen dates. Fate point guarantees require selecting the matching banner and weapon.'**
  String get plannerManualIdentityNotice;

  /// No description provided for @oneShotCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Single attempt: cost to the next 5-star'**
  String get oneShotCycleTitle;

  /// No description provided for @oneShotCycleLimit.
  ///
  /// In en, this message translates to:
  /// **'Maximum cost of one cycle'**
  String get oneShotCycleLimit;

  /// No description provided for @oneShotCycleExplanation.
  ///
  /// In en, this message translates to:
  /// **'These probabilities describe reaching a 5-star, not obtaining the selected item. A lost attempt stops here and carries the resulting state to the next target.'**
  String get oneShotCycleExplanation;

  /// No description provided for @selectedWeapon.
  ///
  /// In en, this message translates to:
  /// **'Selected weapon for Epitomized Path'**
  String get selectedWeapon;

  /// No description provided for @chooseWeapon.
  ///
  /// In en, this message translates to:
  /// **'Choose a featured weapon'**
  String get chooseWeapon;

  /// No description provided for @oneShotItemChance.
  ///
  /// In en, this message translates to:
  /// **'Modeled chance of obtaining one copy if you complete the attempt: {chance}%'**
  String oneShotItemChance(String chance);

  /// No description provided for @cycleConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence of reaching a 5-star'**
  String get cycleConfidence;

  /// No description provided for @cycleTail.
  ///
  /// In en, this message translates to:
  /// **'Late 5-star in a single cycle'**
  String get cycleTail;

  /// No description provided for @deleteIncome.
  ///
  /// In en, this message translates to:
  /// **'Delete income source'**
  String get deleteIncome;

  /// No description provided for @zzzExclusiveRescreening.
  ///
  /// In en, this message translates to:
  /// **'Exclusive Rescreening'**
  String get zzzExclusiveRescreening;

  /// No description provided for @zzzWEngineReverberation.
  ///
  /// In en, this message translates to:
  /// **'W-Engine Reverberation'**
  String get zzzWEngineReverberation;

  /// No description provided for @openGame.
  ///
  /// In en, this message translates to:
  /// **'Open {game}'**
  String openGame(String game);

  /// No description provided for @gameStatusCheckFailedFor.
  ///
  /// In en, this message translates to:
  /// **'Could not check the {game} client status.'**
  String gameStatusCheckFailedFor(String game);

  /// No description provided for @accountIdentityUnavailableFor.
  ///
  /// In en, this message translates to:
  /// **'Gachy could not identify a UID in the newest {history} session. Open {history} on the other account, make sure it contains at least one record, then try again.'**
  String accountIdentityUnavailableFor(String history);

  /// No description provided for @selectedAccountUnavailableFor.
  ///
  /// In en, this message translates to:
  /// **'The newest {history} belongs to another account. Use Add account to import it, or reopen {history} on the selected account.'**
  String selectedAccountUnavailableFor(String history);

  /// No description provided for @gameSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'The {game} session expired. Open {history} once, then try again.'**
  String gameSessionExpired(String game, String history);

  /// No description provided for @gameSessionInvalid.
  ///
  /// In en, this message translates to:
  /// **'The cached {game} session is invalid. Open {history} once, then try again.'**
  String gameSessionInvalid(String game, String history);

  /// No description provided for @gameCacheMissing.
  ///
  /// In en, this message translates to:
  /// **'No {history} session was found. Open it once inside {game}, then try again.'**
  String gameCacheMissing(String game, String history);

  /// No description provided for @noRecordsInPool.
  ///
  /// In en, this message translates to:
  /// **'This pool has no records yet. Import from {game} or add one manually.'**
  String noRecordsInPool(String game);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
