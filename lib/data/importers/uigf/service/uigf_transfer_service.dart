import 'package:drift/drift.dart';

import '../../../../domain/models/account.dart';
import '../../../../domain/games/game_id.dart';
import '../../../../domain/games/hoyo_game_profile.dart';
import '../../../../domain/models/backup_record.dart';
import '../../../../domain/models/import_result.dart';
import '../../../../domain/models/wish.dart';
import '../../../../domain/repositories/account_repository.dart';
import '../../../../domain/repositories/wish_repository.dart';
import '../../../../domain/repositories/backup_repository.dart';
import '../../../database/app_database.dart';
import '../../../importers/genshin/log_sanitizer.dart';
import '../../../reference/reference_data_service.dart';
import '../../../reference/server_time_helper.dart';
import '../mappers/uigf_domain_mapper.dart';
import '../mappers/uigf_time_mapper.dart';
import '../models/uigf_42_document.dart';
import '../models/uigf_42_hk4e_account.dart';
import '../models/uigf_42_hk4e_ugc_account.dart';
import '../models/uigf_42_game_account.dart';
import '../validation/uigf_validation_result.dart';
import 'uigf_42_exporter.dart';
import 'uigf_42_importer.dart';

class UigfImportExecutionResult {
  final bool isSuccess;
  final int accountsProcessed;
  final int wishesInserted;
  final int duplicateWishes;
  final int conflictWishes;
  final int ugcRecordsInserted;
  final List<WishConflict> conflicts;
  final String? errorMessage;
  final bool postImportBackupVerified;
  final String? backupWarning;

  const UigfImportExecutionResult({
    required this.isSuccess,
    this.accountsProcessed = 0,
    this.wishesInserted = 0,
    this.duplicateWishes = 0,
    this.conflictWishes = 0,
    this.ugcRecordsInserted = 0,
    this.conflicts = const [],
    this.errorMessage,
    this.postImportBackupVerified = false,
    this.backupWarning,
  });
}

class UigfImportPreview {
  final Uigf42Document document;
  final List<String> accountUids;
  final int totalWishes;
  final int newWishes;
  final int duplicateWishes;
  final int conflictWishes;
  final int ugcRecords;

  const UigfImportPreview({
    required this.document,
    required this.accountUids,
    required this.totalWishes,
    required this.newWishes,
    required this.duplicateWishes,
    required this.conflictWishes,
    required this.ugcRecords,
  });
}

class UigfTransferService {
  final WishRepository wishRepository;
  final AccountRepository accountRepository;
  final AppDatabase database;
  final Uigf42Importer importer;
  final Uigf42Exporter exporter;
  final ReferenceDataService? referenceDataService;
  final BackupRepository? backupRepository;

  UigfTransferService({
    required this.wishRepository,
    required this.accountRepository,
    required this.database,
    this.importer = const Uigf42Importer(),
    this.exporter = const Uigf42Exporter(),
    this.referenceDataService,
    this.backupRepository,
  });

  /// Validates and parses raw UIGF JSON into structured document and diagnostics.
  ({Uigf42Document? document, UigfValidationResult validation}) inspectUigfFile(
    String jsonString,
  ) {
    return importer.parseAndValidate(jsonString);
  }

  Future<UigfImportPreview> previewUigfImport(Uigf42Document document) async {
    var total = 0;
    var incoming = 0;
    var duplicates = 0;
    var conflicts = 0;
    var ugc = 0;
    final uids = <String>{};

    for (final account in document.hk4e ?? const <Uigf42Hk4eAccount>[]) {
      final uid = account.uid.trim();
      uids.add(uid);
      total += account.list.length;
      final existingAccount = await accountRepository.getAccountByUid(uid);
      if (existingAccount == null) {
        incoming += account.list.length;
        continue;
      }
      final byId = {
        for (final wish in await wishRepository.getByExternalIds(
          existingAccount.internalId,
          account.list.map((wish) => wish.id),
        ))
          wish.externalWishId: wish,
      };
      for (final wish in account.list) {
        final current = byId[wish.id];
        if (current == null) {
          incoming++;
        } else if ((wish.itemId.isEmpty || current.itemId == wish.itemId) &&
            (wish.name == null || current.itemName == wish.name) &&
            (wish.rankType == null ||
                current.rarity == int.tryParse(wish.rankType!))) {
          duplicates++;
        } else {
          conflicts++;
        }
      }
    }

    for (final account in document.hk4eUgc ?? const <Uigf42Hk4eUgcAccount>[]) {
      uids.add(account.uid.trim());
      ugc += account.list.length;
    }

    Future<void> previewGame(
      GameId gameId,
      List<Uigf42GameAccount> accounts,
    ) async {
      final profile = HoyoGameProfile.forGame(gameId);
      for (final account in accounts) {
        final uid = account.uid.trim();
        uids.add('${gameId.storageKey}:$uid');
        total += account.list.length;
        final existing = await accountRepository.getAccountByUid(
          uid,
          gameId: gameId,
        );
        if (existing == null) {
          incoming += account.list.length;
          continue;
        }
        final existingById = {
          for (final pull in await wishRepository.getByExternalIds(
            existing.internalId,
            account.list.map((pull) => pull.id),
          ))
            pull.externalWishId: pull,
        };
        for (final pull in account.list) {
          final current = existingById[pull.id];
          if (current == null) {
            incoming++;
          } else if (current.itemId == pull.itemId &&
              current.gachaType == pull.gachaType &&
              (pull.rankType == null ||
                  current.rarity ==
                      profile.normalizeRarity(
                        int.tryParse(pull.rankType!) ?? -1,
                      ))) {
            duplicates++;
          } else {
            conflicts++;
          }
        }
      }
    }

    await previewGame(
      GameId.honkaiStarRail,
      document.hkrpg ?? const <Uigf42GameAccount>[],
    );
    await previewGame(
      GameId.zenlessZoneZero,
      document.nap ?? const <Uigf42GameAccount>[],
    );

    return UigfImportPreview(
      document: document,
      accountUids: uids.toList(growable: false),
      totalWishes: total,
      newWishes: incoming,
      duplicateWishes: duplicates,
      conflictWishes: conflicts,
      ugcRecords: ugc,
    );
  }

  /// Commits validated UIGF document into SQLite database for selected UIDs.
  Future<UigfImportExecutionResult> commitUigfImport({
    required Uigf42Document document,
    List<String>? selectedUids,
    String? importSessionId,
  }) async {
    if (!document.hasGenshinData &&
        !document.hasUgcData &&
        !document.hasStarRailData &&
        !document.hasZenlessData) {
      return const UigfImportExecutionResult(
        isSuccess: false,
        errorMessage:
            'The selected UIGF file does not contain supported game data.',
      );
    }

    final settings = await database.settingsDao.getSettings();
    final importStartedAt = DateTime.now().toUtc();
    final effectiveImportSessionId =
        importSessionId ?? 'uigf_${DateTime.now().microsecondsSinceEpoch}';

    int totalWishesInserted = 0;
    int totalDuplicates = 0;
    int totalConflicts = 0;
    int totalUgcInserted = 0;
    final allConflicts = <WishConflict>[];

    final existingAccounts = await accountRepository.getAllAccounts();
    final accountMapByUid = {
      for (final a in existingAccounts) '${a.gameId.storageKey}:${a.uid}': a,
    };

    final processedUids = <String>{};
    Account? markerAccount;
    var markerSessionCreated = false;

    Future<void> ensureOwnedImportSession(Account account) async {
      if (importSessionId != null || markerSessionCreated) return;
      markerAccount = account;
      await database.importSessionDao.insertSession(
        ImportSessionsTableCompanion.insert(
          id: effectiveImportSessionId,
          accountId: account.internalId,
          source: 'uigf',
          startedAt: importStartedAt,
          status: const Value('in_progress'),
        ),
      );
      markerSessionCreated = true;
    }

    await database.transaction(() async {
      // 1. Process hk4e standard wishes
      if (document.hk4e != null) {
        for (final uigfAcc in document.hk4e!) {
          final uid = uigfAcc.uid.trim();
          if (selectedUids != null && !selectedUids.contains(uid)) {
            continue; // Skip accounts not selected by user
          }

          // Find or create account profile
          Account account;
          final accountKey = '${GameId.genshinImpact.storageKey}:$uid';
          if (accountMapByUid.containsKey(accountKey)) {
            account = accountMapByUid[accountKey]!;
          } else {
            final region = _regionForUigfAccount(
              gameId: GameId.genshinImpact,
              uid: uid,
              timezone: uigfAcc.timezone,
            );
            final newAccount = Account(
              gameId: GameId.genshinImpact,
              internalId: GameAccountKey(
                gameId: GameId.genshinImpact,
                uid: uid,
              ).internalId,
              uid: uid,
              server: region.displayName,
              label: 'UID $uid (${region.displayName})',
              createdAt: DateTime.now().toUtc(),
              lastUsedAt: DateTime.now().toUtc(),
            );
            await accountRepository.createAccount(newAccount);
            account = newAccount;
            accountMapByUid[accountKey] = account;
          }

          processedUids.add(uid);
          await ensureOwnedImportSession(account);

          final domainWishes = uigfAcc.list.map((w) {
            return UigfDomainMapper.toDomainWish(
              w,
              accountId: account.internalId,
              timezoneOffsetHours: uigfAcc.timezone,
              importSessionId: effectiveImportSessionId,
              lang: uigfAcc.lang,
            );
          }).toList();

          final result = await wishRepository.insertMany(domainWishes);
          totalWishesInserted += result.inserted;
          totalDuplicates += result.duplicates;
          totalConflicts += result.conflicts;
          allConflicts.addAll(result.conflictDetails);
        }
      }

      // 2. Process hk4e_ugc (Miliastra Wonderland) isolated persistence
      if (document.hk4eUgc != null) {
        final ugcCompanions = <UgcRecordsTableCompanion>[];

        for (final ugcAcc in document.hk4eUgc!) {
          final uid = ugcAcc.uid.trim();
          if (selectedUids != null && !selectedUids.contains(uid)) {
            continue;
          }

          // Ensure account profile exists even if hk4e is absent (UGC-only document)
          final accountKey = '${GameId.genshinImpact.storageKey}:$uid';
          if (!accountMapByUid.containsKey(accountKey)) {
            final region = _regionForUigfAccount(
              gameId: GameId.genshinImpact,
              uid: uid,
              timezone: ugcAcc.timezone,
            );
            final newAccount = Account(
              gameId: GameId.genshinImpact,
              internalId: GameAccountKey(
                gameId: GameId.genshinImpact,
                uid: uid,
              ).internalId,
              uid: uid,
              server: region.displayName,
              label: 'UID $uid (${region.displayName})',
              createdAt: DateTime.now().toUtc(),
              lastUsedAt: DateTime.now().toUtc(),
            );
            await accountRepository.createAccount(newAccount);
            accountMapByUid[accountKey] = newAccount;
          }

          processedUids.add(uid);
          await ensureOwnedImportSession(accountMapByUid[accountKey]!);

          for (final rec in ugcAcc.list) {
            final utcTime = UigfTimeMapper.parseToUtc(
              rec.time,
              ugcAcc.timezone,
            );

            ugcCompanions.add(
              UgcRecordsTableCompanion(
                id: Value(rec.id),
                uid: Value(uid),
                scheduleId: Value(rec.scheduleId),
                itemType: Value(rec.itemType),
                itemId: Value(rec.itemId),
                itemName: Value(rec.itemName),
                rankType: Value(rec.rankType),
                timeUtc: Value(utcTime),
                originalLocalTime: Value(rec.time),
                opGachaType: Value(rec.opGachaType),
                timezone: Value(ugcAcc.timezone),
                lang: Value(ugcAcc.lang),
                createdAt: Value(DateTime.now().toUtc()),
              ),
            );
          }
        }

        if (ugcCompanions.isNotEmpty) {
          totalUgcInserted = await database.ugcRecordDao.insertOrIgnoreRecords(
            ugcCompanions,
          );
        }
      }

      Future<void> importGameAccounts(
        GameId gameId,
        List<Uigf42GameAccount> gameAccounts,
      ) async {
        for (final incomingAccount in gameAccounts) {
          final uid = incomingAccount.uid.trim();
          if (selectedUids != null &&
              !selectedUids.contains(uid) &&
              !selectedUids.contains('${gameId.storageKey}:$uid')) {
            continue;
          }
          final key = '${gameId.storageKey}:$uid';
          var account = accountMapByUid[key];
          if (account == null) {
            final region = _regionForUigfAccount(
              gameId: gameId,
              uid: uid,
              timezone: incomingAccount.timezone,
            );
            account = Account(
              gameId: gameId,
              internalId: GameAccountKey(gameId: gameId, uid: uid).internalId,
              uid: uid,
              server: region.displayName,
              label: 'UID $uid (${region.displayName})',
              createdAt: DateTime.now().toUtc(),
              lastUsedAt: DateTime.now().toUtc(),
            );
            await accountRepository.createAccount(account);
            accountMapByUid[key] = account;
          }
          processedUids.add(key);
          await ensureOwnedImportSession(account);
          final wishes = incomingAccount.list
              .map(
                (pull) => UigfDomainMapper.gamePullToDomain(
                  pull,
                  gameId: gameId,
                  accountId: account!.internalId,
                  timezoneOffsetHours: incomingAccount.timezone,
                  importSessionId: effectiveImportSessionId,
                  lang: incomingAccount.lang,
                ),
              )
              .toList(growable: false);
          final result = await wishRepository.insertMany(wishes);
          totalWishesInserted += result.inserted;
          totalDuplicates += result.duplicates;
          totalConflicts += result.conflicts;
          allConflicts.addAll(result.conflictDetails);
        }
      }

      await importGameAccounts(
        GameId.honkaiStarRail,
        document.hkrpg ?? const <Uigf42GameAccount>[],
      );
      await importGameAccounts(
        GameId.zenlessZoneZero,
        document.nap ?? const <Uigf42GameAccount>[],
      );

      if (markerSessionCreated) {
        await database.importSessionDao.updateSession(
          ImportSessionsTableCompanion(
            id: Value(effectiveImportSessionId),
            accountId: Value(markerAccount!.internalId),
            source: const Value('uigf'),
            startedAt: Value(importStartedAt),
            completedAt: Value(DateTime.now().toUtc()),
            recordsDetected: Value(totalWishesInserted + totalDuplicates),
            recordsAdded: Value(totalWishesInserted + totalUgcInserted),
            duplicates: Value(totalDuplicates),
            conflicts: Value(totalConflicts),
            status: const Value('completed'),
          ),
        );
      }
    });

    await database.verifyCommittedState();
    await database.checkpointWal();

    var postImportBackupVerified = false;
    String? backupWarning;
    if ((totalWishesInserted > 0 || totalUgcInserted > 0) &&
        (settings?.isAutoBackupEnabled ?? true) &&
        backupRepository != null) {
      try {
        await backupRepository!.createSnapshot(
          type: BackupType.afterImport,
          note: 'Verified recovery point after successful UIGF import',
        );
        postImportBackupVerified = true;
      } catch (error) {
        backupWarning = LogSanitizer.sanitize(error.toString());
      }
    }

    return UigfImportExecutionResult(
      isSuccess: true,
      accountsProcessed: processedUids.length,
      wishesInserted: totalWishesInserted,
      duplicateWishes: totalDuplicates,
      conflictWishes: totalConflicts,
      ugcRecordsInserted: totalUgcInserted,
      conflicts: allConflicts,
      postImportBackupVerified: postImportBackupVerified,
      backupWarning: backupWarning,
    );
  }

  ServerRegion _regionForUigfAccount({
    required GameId gameId,
    required String uid,
    required int timezone,
  }) {
    if (timezone == ServerRegion.america.offsetHours) {
      return ServerRegion.america;
    }
    if (timezone == ServerRegion.europe.offsetHours) {
      return ServerRegion.europe;
    }
    final inferred = ServerRegion.resolve(uid: uid, gameId: gameId);
    if (timezone == 8 && inferred.offsetHours == 8) return inferred;
    return inferred;
  }

  /// Exports database data for given accounts into a UIGF 4.2 JSON payload.
  Future<UigfExportSummary> exportAccountsToUigf({
    required List<String> accountIds,
    DateTime? now,
  }) async {
    final accountDatasets =
        <
          ({
            Account account,
            List<Wish> wishes,
            List<UgcRecordEntry>? ugcRecords,
          })
        >[];

    for (final accId in accountIds) {
      final account = await accountRepository.getAccountById(accId);
      if (account == null) continue;

      final wishes = await wishRepository.getWishes(
        accountId: accId,
        limit: 100000, // retrieve all
      );

      final enrichedWishes =
          referenceDataService != null && account.gameId == GameId.genshinImpact
          ? await referenceDataService!.enrichWishesWithCanonicalIdentity(
              wishes,
            )
          : wishes;

      final ugcRecords = await database.ugcRecordDao.getRecordsForUid(
        account.uid,
      );

      accountDatasets.add((
        account: account,
        wishes: enrichedWishes,
        ugcRecords: ugcRecords.isNotEmpty ? ugcRecords : null,
      ));
    }

    return exporter.exportDocument(accountDatasets: accountDatasets, now: now);
  }
}
