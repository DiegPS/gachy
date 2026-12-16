import 'package:drift/drift.dart';

import '../../../domain/models/account.dart';
import '../../../domain/games/game_id.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/backup_record.dart';
import '../../../domain/models/banner_type.dart';
import '../../../domain/models/income_source.dart';
import '../../../domain/models/planner_target.dart';
import '../../../domain/models/resource_state.dart';
import '../../../domain/models/wish.dart';
import '../app_database.dart';

/// Explicit, stable enum serializers and deserializers (never using enum.index)
class DbEnumCodec {
  DbEnumCodec._();

  static String gameIdToString(GameId gameId) => gameId.storageKey;

  static GameId gameIdFromString(String raw) => GameId.fromStorage(raw);

  static String bannerTypeToString(BannerType type) {
    switch (type) {
      case BannerType.characterEvent:
        return 'character_event';
      case BannerType.weaponEvent:
        return 'weapon_event';
      case BannerType.standard:
        return 'standard';
      case BannerType.chronicled:
        return 'chronicled';
      case BannerType.beginner:
        return 'beginner';
      case BannerType.hsrCharacterEvent:
        return 'hsr_character_event';
      case BannerType.hsrLightConeEvent:
        return 'hsr_light_cone_event';
      case BannerType.hsrCollaborationCharacter:
        return 'hsr_collaboration_character';
      case BannerType.hsrCollaborationLightCone:
        return 'hsr_collaboration_light_cone';
      case BannerType.hsrStandard:
        return 'hsr_standard';
      case BannerType.hsrDeparture:
        return 'hsr_departure';
      case BannerType.zzzExclusive:
        return 'zzz_exclusive';
      case BannerType.zzzWEngine:
        return 'zzz_w_engine';
      case BannerType.zzzStable:
        return 'zzz_stable';
      case BannerType.zzzBangboo:
        return 'zzz_bangboo';
      case BannerType.zzzExclusiveRescreening:
        return 'zzz_exclusive_rescreening';
      case BannerType.zzzWEngineReverberation:
        return 'zzz_w_engine_reverberation';
      case BannerType.unknown:
        return 'unknown';
    }
  }

  static BannerType bannerTypeFromString(String raw) {
    switch (raw) {
      case 'character_event':
        return BannerType.characterEvent;
      case 'weapon_event':
        return BannerType.weaponEvent;
      case 'standard':
        return BannerType.standard;
      case 'chronicled':
        return BannerType.chronicled;
      case 'beginner':
        return BannerType.beginner;
      case 'hsr_character_event':
        return BannerType.hsrCharacterEvent;
      case 'hsr_light_cone_event':
        return BannerType.hsrLightConeEvent;
      case 'hsr_collaboration_character':
        return BannerType.hsrCollaborationCharacter;
      case 'hsr_collaboration_light_cone':
        return BannerType.hsrCollaborationLightCone;
      case 'hsr_standard':
        return BannerType.hsrStandard;
      case 'hsr_departure':
        return BannerType.hsrDeparture;
      case 'zzz_exclusive':
        return BannerType.zzzExclusive;
      case 'zzz_w_engine':
        return BannerType.zzzWEngine;
      case 'zzz_stable':
        return BannerType.zzzStable;
      case 'zzz_bangboo':
        return BannerType.zzzBangboo;
      case 'zzz_exclusive_rescreening':
        return BannerType.zzzExclusiveRescreening;
      case 'zzz_w_engine_reverberation':
        return BannerType.zzzWEngineReverberation;
      case 'unknown':
        return BannerType.unknown;
      default:
        return BannerType.unknown;
    }
  }

  static String itemTypeToString(WishItemType type) {
    switch (type) {
      case WishItemType.character:
        return 'character';
      case WishItemType.weapon:
        return 'weapon';
      case WishItemType.companion:
        return 'companion';
    }
  }

  static WishItemType itemTypeFromString(String raw) {
    return switch (raw) {
      'weapon' => WishItemType.weapon,
      'companion' => WishItemType.companion,
      _ => WishItemType.character,
    };
  }

  static String wishSourceToString(WishSource source) {
    switch (source) {
      case WishSource.automatic:
        return 'automatic';
      case WishSource.uigf:
        return 'uigf';
      case WishSource.paimonBackup:
        return 'paimon_backup';
      case WishSource.manual:
        return 'manual';
      case WishSource.appBackup:
        return 'app_backup';
    }
  }

  static WishSource wishSourceFromString(String raw) {
    switch (raw) {
      case 'automatic':
        return WishSource.automatic;
      case 'uigf':
        return WishSource.uigf;
      case 'paimon_backup':
      case 'paimonBackup':
        return WishSource.paimonBackup;
      case 'manual':
        return WishSource.manual;
      case 'app_backup':
      case 'appBackup':
        return WishSource.appBackup;
      default:
        return WishSource.manual;
    }
  }

  static String wishResultToString(WishResult result) {
    switch (result) {
      case WishResult.featured:
        return 'featured';
      case WishResult.offBanner:
        return 'off_banner';
      case WishResult.guaranteed:
        return 'guaranteed';
      case WishResult.unknown:
        return 'unknown';
      case WishResult.notApplicable:
        return 'not_applicable';
    }
  }

  static WishResult wishResultFromString(String raw) {
    switch (raw) {
      case 'featured':
        return WishResult.featured;
      case 'off_banner':
      case 'offBanner':
        return WishResult.offBanner;
      case 'guaranteed':
        return WishResult.guaranteed;
      case 'not_applicable':
      case 'notApplicable':
        return WishResult.notApplicable;
      case 'unknown':
      default:
        return WishResult.unknown;
    }
  }

  static String radianceResolutionToString(RadianceResolution resolution) {
    switch (resolution) {
      case RadianceResolution.confirmed:
        return 'confirmed';
      case RadianceResolution.notTriggered:
        return 'not_triggered';
      case RadianceResolution.possible:
        return 'possible';
      case RadianceResolution.notApplicable:
        return 'not_applicable';
      case RadianceResolution.unknown:
        return 'unknown';
    }
  }

  static RadianceResolution radianceResolutionFromString(String raw) {
    switch (raw) {
      case 'confirmed':
        return RadianceResolution.confirmed;
      case 'not_triggered':
      case 'notTriggered':
        return RadianceResolution.notTriggered;
      case 'possible':
        return RadianceResolution.possible;
      case 'unknown':
        return RadianceResolution.unknown;
      case 'not_applicable':
      case 'notApplicable':
      default:
        return RadianceResolution.notApplicable;
    }
  }

  static String targetPriorityToString(TargetPriority priority) {
    switch (priority) {
      case TargetPriority.hardLock:
        return 'hard_lock';
      case TargetPriority.optional:
        return 'optional';
      case TargetPriority.oneShot:
        return 'one_shot';
    }
  }

  static TargetPriority targetPriorityFromString(String raw) {
    switch (raw) {
      case 'hard_lock':
      case 'hardLock':
        return TargetPriority.hardLock;
      case 'optional':
        return TargetPriority.optional;
      case 'one_shot':
      case 'oneShot':
        return TargetPriority.oneShot;
      default:
        return TargetPriority.optional;
    }
  }

  static String incomeFrequencyToString(IncomeFrequency freq) {
    switch (freq) {
      case IncomeFrequency.daily:
        return 'daily';
      case IncomeFrequency.perPatch:
        return 'per_patch';
      case IncomeFrequency.oneTime:
        return 'one_time';
    }
  }

  static IncomeFrequency incomeFrequencyFromString(String raw) {
    switch (raw) {
      case 'daily':
        return IncomeFrequency.daily;
      case 'per_patch':
      case 'perPatch':
        return IncomeFrequency.perPatch;
      case 'one_time':
      case 'oneTime':
        return IncomeFrequency.oneTime;
      default:
        return IncomeFrequency.oneTime;
    }
  }

  static String targetDateSourceToString(TargetDateSource source) {
    switch (source) {
      case TargetDateSource.officialBanner:
        return 'official_banner';
      case TargetDateSource.estimated:
        return 'estimated';
      case TargetDateSource.manual:
        return 'manual';
    }
  }

  static TargetDateSource targetDateSourceFromString(String raw) {
    switch (raw) {
      case 'official_banner':
      case 'officialBanner':
        return TargetDateSource.officialBanner;
      case 'manual':
        return TargetDateSource.manual;
      case 'estimated':
      default:
        return TargetDateSource.estimated;
    }
  }

  static String incomeConfidenceToString(IncomeConfidence conf) {
    switch (conf) {
      case IncomeConfidence.fixedManual:
        return 'fixed_manual';
      case IncomeConfidence.recurringUserEnabled:
        return 'recurring_user_enabled';
      case IncomeConfidence.estimated:
        return 'estimated';
    }
  }

  static IncomeConfidence incomeConfidenceFromString(String raw) {
    switch (raw) {
      case 'fixed_manual':
      case 'fixedManual':
        return IncomeConfidence.fixedManual;
      case 'estimated':
        return IncomeConfidence.estimated;
      case 'recurring_user_enabled':
      case 'recurringUserEnabled':
      default:
        return IncomeConfidence.recurringUserEnabled;
    }
  }

  static String backupTypeToString(BackupType type) {
    switch (type) {
      case BackupType.autoSnapshot:
        return 'auto_snapshot';
      case BackupType.beforeImport:
        return 'before_import';
      case BackupType.afterImport:
        return 'after_import';
      case BackupType.beforeRestore:
        return 'before_restore';
      case BackupType.manual:
        return 'manual';
      case BackupType.cloud:
        return 'cloud';
    }
  }

  static BackupType backupTypeFromString(String raw) {
    switch (raw) {
      case 'auto_snapshot':
      case 'autoSnapshot':
        return BackupType.autoSnapshot;
      case 'before_import':
      case 'beforeImport':
        return BackupType.beforeImport;
      case 'after_import':
      case 'afterImport':
        return BackupType.afterImport;
      case 'before_restore':
      case 'beforeRestore':
        return BackupType.beforeRestore;
      case 'manual':
        return BackupType.manual;
      case 'cloud':
        return BackupType.cloud;
      default:
        return BackupType.manual;
    }
  }

  static String appLanguageToString(AppLanguage lang) => lang.code;

  static AppLanguage appLanguageFromString(String raw) {
    return switch (raw) {
      'es' => AppLanguage.spanish,
      'en' => AppLanguage.english,
      _ => AppLanguage.system,
    };
  }
}

/// Conversion extensions bridging generated Drift row types and domain models
extension AccountMapper on AccountEntry {
  Account toDomain() => Account(
    gameId: DbEnumCodec.gameIdFromString(gameId),
    internalId: id,
    uid: uid,
    server: server,
    nickname: nickname,
    label: customLabel,
    createdAt: createdAt,
    lastUsedAt: lastUsedAt,
  );
}

extension AccountDomainMapper on Account {
  AccountsTableCompanion toCompanion() => AccountsTableCompanion(
    id: Value(internalId),
    gameId: Value(DbEnumCodec.gameIdToString(gameId)),
    uid: Value(uid),
    server: Value(server),
    nickname: Value(nickname),
    customLabel: Value(label),
    createdAt: Value(createdAt),
    lastUsedAt: Value(lastUsedAt),
  );
}

extension WishMapper on WishEntry {
  Wish toDomain() => Wish(
    gameId: DbEnumCodec.gameIdFromString(gameId),
    id: id,
    accountId: accountId,
    externalWishId: externalWishId,
    time: time.isUtc ? time : time.toUtc(),
    itemName: itemName,
    itemId: itemId,
    itemType: DbEnumCodec.itemTypeFromString(itemType),
    rarity: rarity,
    gachaType: gachaType,
    bannerType: DbEnumCodec.bannerTypeFromString(bannerType),
    bannerId: bannerId,
    bannerName: bannerName,
    source: DbEnumCodec.wishSourceFromString(source),
    importSessionId: importSessionId,
    pity: pity,
    result: DbEnumCodec.wishResultFromString(result),
    radianceResolution: DbEnumCodec.radianceResolutionFromString(
      radianceResolution,
    ),
    previousFiveStarName: previousFiveStarName,
    wishesSincePreviousFiveStar: wishesSincePreviousFiveStar,
    rawLang: rawLang,
    createdAt: createdAt.isUtc ? createdAt : createdAt.toUtc(),
  );
}

extension WishDomainMapper on Wish {
  WishesTableCompanion toCompanion() => WishesTableCompanion(
    id: Value(id),
    gameId: Value(DbEnumCodec.gameIdToString(gameId)),
    accountId: Value(accountId),
    externalWishId: Value(externalWishId),
    time: Value(time.isUtc ? time : time.toUtc()),
    itemName: Value(itemName),
    itemId: Value(itemId),
    itemType: Value(DbEnumCodec.itemTypeToString(itemType)),
    rarity: Value(rarity),
    gachaType: Value(gachaType),
    bannerType: Value(DbEnumCodec.bannerTypeToString(bannerType)),
    bannerId: Value(bannerId),
    bannerName: Value(bannerName),
    source: Value(DbEnumCodec.wishSourceToString(source)),
    importSessionId: Value(importSessionId),
    pity: Value(pity),
    result: Value(DbEnumCodec.wishResultToString(result)),
    radianceResolution: Value(
      DbEnumCodec.radianceResolutionToString(radianceResolution),
    ),
    previousFiveStarName: Value(previousFiveStarName),
    wishesSincePreviousFiveStar: Value(wishesSincePreviousFiveStar),
    rawLang: Value(rawLang),
    createdAt: Value(createdAt),
  );
}

extension ResourceMapper on ResourceEntry {
  ResourceState toDomain() => ResourceState(
    primogems: primogems,
    intertwinedFates: intertwinedFates,
    acquaintFates: acquaintFates,
    starglitter: starglitter,
    genesisCrystals: genesisCrystals,
  );
}

extension ResourceDomainMapper on ResourceState {
  ResourcesTableCompanion toCompanion(String accountId) =>
      ResourcesTableCompanion(
        accountId: Value(accountId),
        primogems: Value(primogems),
        intertwinedFates: Value(intertwinedFates),
        acquaintFates: Value(acquaintFates),
        starglitter: Value(starglitter),
        genesisCrystals: Value(genesisCrystals),
        updatedAt: Value(DateTime.now().toUtc()),
      );
}

extension PlannerTargetMapper on PlannerTargetEntry {
  PlannerTarget toDomain() => PlannerTarget(
    id: id,
    accountId: accountId,
    name: name,
    canonicalItemId: canonicalItemId,
    bannerInstanceId: bannerInstanceId,
    itemType: DbEnumCodec.itemTypeFromString(itemType),
    currentCopies: currentCopies,
    desiredCopies: desiredCopies,
    priority: DbEnumCodec.targetPriorityFromString(priority),
    availableFrom: availableFrom != null
        ? (availableFrom!.isUtc ? availableFrom : availableFrom!.toUtc())
        : null,
    deadline: deadline != null
        ? (deadline!.isUtc ? deadline : deadline!.toUtc())
        : null,
    dateSource: DbEnumCodec.targetDateSourceFromString(dateSource),
    needsReview: needsReview,
    orderIndex: orderIndex,
    note: note,
  );
}

extension PlannerTargetDomainMapper on PlannerTarget {
  PlannerTargetsTableCompanion toCompanion() => PlannerTargetsTableCompanion(
    id: Value(id),
    accountId: Value(accountId),
    name: Value(name),
    canonicalItemId: Value(canonicalItemId),
    bannerInstanceId: Value(bannerInstanceId),
    itemType: Value(DbEnumCodec.itemTypeToString(itemType)),
    desiredState: Value(desiredState),
    priority: Value(DbEnumCodec.targetPriorityToString(priority)),
    estimatedDate: Value(deadline.isUtc ? deadline : deadline.toUtc()),
    orderIndex: Value(orderIndex),
    note: Value(note),
    currentCopies: Value(currentCopies),
    desiredCopies: Value(desiredCopies),
    availableFrom: Value(
      availableFrom.isUtc ? availableFrom : availableFrom.toUtc(),
    ),
    deadline: Value(deadline.isUtc ? deadline : deadline.toUtc()),
    dateSource: Value(DbEnumCodec.targetDateSourceToString(dateSource)),
    needsReview: Value(needsReview),
    enabled: const Value(true),
    createdAt: Value(DateTime.now().toUtc()),
    updatedAt: Value(DateTime.now().toUtc()),
  );
}

extension IncomeSourceMapper on IncomeSourceEntry {
  IncomeSource toDomain() => IncomeSource(
    id: id,
    name: name,
    amount: amount,
    frequency: DbEnumCodec.incomeFrequencyFromString(frequency),
    startDate: startDate.isUtc ? startDate : startDate.toUtc(),
    endDate: endDate.isUtc ? endDate : endDate.toUtc(),
    isEnabled: isEnabled,
    category: category,
    confidence: DbEnumCodec.incomeConfidenceFromString(confidence),
  );
}

extension IncomeSourceDomainMapper on IncomeSource {
  IncomeSourcesTableCompanion toCompanion(String accountId) =>
      IncomeSourcesTableCompanion(
        id: Value(id),
        accountId: Value(accountId),
        name: Value(name),
        amount: Value(amount),
        frequency: Value(DbEnumCodec.incomeFrequencyToString(frequency)),
        startDate: Value(startDate),
        endDate: Value(endDate),
        isEnabled: Value(isEnabled),
        category: Value(category),
        confidence: Value(DbEnumCodec.incomeConfidenceToString(confidence)),
        createdAt: Value(DateTime.now().toUtc()),
        updatedAt: Value(DateTime.now().toUtc()),
      );
}

extension SettingsMapper on SettingsEntry {
  AppSettings toDomain() => AppSettings(
    themePreference: AppThemePreference.values.firstWhere(
      (mode) => mode.name == themeMode,
      orElse: () =>
          isDarkMode ? AppThemePreference.dark : AppThemePreference.light,
    ),
    language: DbEnumCodec.appLanguageFromString(language),
    isAutoBackupEnabled: isAutoBackupEnabled,
    maxManualSnapshots: maxManualSnapshots,
    showRadiancePredictions: showRadiancePredictions,
    collapseSidebar: collapseSidebar,
  );
}

extension SettingsDomainMapper on AppSettings {
  SettingsTableCompanion toCompanion({String? lastActiveAccountId}) =>
      SettingsTableCompanion(
        id: const Value('global'),
        isDarkMode: Value(isDarkMode),
        themeMode: Value(themePreference.name),
        language: Value(DbEnumCodec.appLanguageToString(language)),
        isAutoBackupEnabled: Value(isAutoBackupEnabled),
        maxManualSnapshots: Value(maxManualSnapshots),
        showRadiancePredictions: Value(showRadiancePredictions),
        collapseSidebar: Value(collapseSidebar),
        lastActiveAccountId: Value(lastActiveAccountId),
      );
}

extension BackupRecordMapper on BackupRecordEntry {
  BackupRecord toDomain() => BackupRecord(
    id: id,
    timestamp: timestamp,
    type: DbEnumCodec.backupTypeFromString(type),
    accountsCount: accountsCount,
    wishesCount: wishesCount,
    fileSizeBytes: fileSizeBytes,
    note: note,
    filePath: filePath,
  );
}

extension BackupRecordDomainMapper on BackupRecord {
  BackupRecordsTableCompanion toCompanion() => BackupRecordsTableCompanion(
    id: Value(id),
    timestamp: Value(timestamp),
    type: Value(DbEnumCodec.backupTypeToString(type)),
    accountsCount: Value(accountsCount),
    wishesCount: Value(wishesCount),
    fileSizeBytes: Value(fileSizeBytes),
    note: Value(note),
    filePath: Value(filePath),
  );
}
