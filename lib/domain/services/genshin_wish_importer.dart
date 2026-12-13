import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:crypto/crypto.dart';

import '../../data/database/app_database.dart';
import '../../data/importers/genshin/gacha_log_client.dart';
import '../../data/importers/genshin/gacha_response_mapper.dart';
import '../../data/importers/genshin/log_sanitizer.dart';
import '../../data/importers/genshin/web_cache_locator.dart';
import '../../data/importers/genshin/wish_url_extractor.dart';
import '../../data/importers/hoyo/hoyo_log_parser.dart';
import '../games/hoyo_game_profile.dart';
import '../games/game_id.dart';
import '../models/account.dart';
import '../models/cancellation_token.dart';
import '../models/import_progress.dart';
import '../models/import_result.dart';
import '../models/wish.dart';
import '../models/wish_auth_context.dart';
import '../models/backup_record.dart';
import '../repositories/account_repository.dart';
import '../repositories/wish_repository.dart';

import '../../data/reference/server_time_helper.dart';
import '../repositories/backup_repository.dart';
import 'wish_sync_policy.dart';

class GenshinWishImporter {
  final AccountRepository accountRepository;
  final WishRepository wishRepository;
  final AppDatabase database;
  final GachaLogClient gachaClient;
  final BackupRepository? backupRepository;
  final HoyoGameProfile profile;

  static const List<String> defaultBanners = ['301', '302', '200', '500'];

  GenshinWishImporter({
    required this.accountRepository,
    required this.wishRepository,
    required this.database,
    GachaLogClient? gachaClient,
    this.backupRepository,
    this.profile = HoyoGameProfile.genshin,
  }) : gachaClient = gachaClient ?? GachaLogClient();

  static String inferServerFromUid(
    String uid, {
    String? regionCode,
    GameId gameId = GameId.genshinImpact,
  }) {
    return ServerRegion.resolve(
      regionCode: regionCode,
      uid: uid,
      gameId: gameId,
    ).displayName;
  }

  /// Executes the full wish import workflow
  Future<ImportResult> execute({
    void Function(ImportProgress)? onProgress,
    bool fullRescan = false,
    List<String>? bannerCodes,
    String? overrideData2Path,
    WishAuthContext? injectedAuthContext,
    CancellationToken? cancellationToken,
    String? preferredAccountUid,
    bool useNewestCacheAccount = false,
    bool activateResolvedAccount = false,
    String? rejectAccountUid,
  }) async {
    WishAuthContext? authContext = injectedAuthContext;
    List<WishAuthContext>? cachedAuthCandidates;
    String? sessionId;
    Account? targetAccount;
    final collectedWishes = <Wish>[];
    final sessionStartTime = DateTime.now();
    var insertedCount = 0;
    var duplicateCount = 0;
    var conflictCount = 0;
    final conflictDetails = <WishConflict>[];
    var postImportBackupVerified = false;
    String? backupWarning;
    final effectiveBannerCodes = bannerCodes ?? profile.bannerCodes;

    try {
      cancellationToken?.throwIfCancelled();

      final settings = await database.settingsDao.getSettings();

      // 1. Locate and extract cache if auth context was not injected
      if (authContext == null) {
        String? data2Path = overrideData2Path;
        if (data2Path == null) {
          onProgress?.call(
            ImportProgress(
              stage: 'detecting',
              message:
                  'Searching for local ${profile.displayName} game data...',
            ),
          );

          final installInfo = await HoyoLogParser.locateAndParse(profile);
          if (installInfo == null) {
            throw WebCacheNotFoundException(
              'Could not find ${profile.displayName} installation.\nPlease ensure the game is installed and its ${profile.historyName} has been opened.',
            );
          }

          data2Path = await WebCacheLocator.locateData2File(
            installInfo.gameDataDir,
            gameName: profile.displayName,
            historyName: profile.historyName,
          );
        }

        cancellationToken?.throwIfCancelled();

        onProgress?.call(
          ImportProgress(
            stage: 'reading_cache',
            message: 'Reading ${profile.historyName} cache (data_2)...',
          ),
        );

        cachedAuthCandidates =
            await WishUrlExtractor.extractCandidatesFromCacheFile(
              data2Path,
              profile: profile,
            );
        authContext = cachedAuthCandidates.first;
      }

      cancellationToken?.throwIfCancelled();

      onProgress?.call(
        const ImportProgress(
          stage: 'connecting',
          message: 'Connecting to HoYoverse gacha endpoint used by the in-game Wish History WebView...',
        ),
      );

      // 2. Discover in-game UID via a quick preliminary call
      String? discoveredUid;
      final normalizedPreferredUid = preferredAccountUid?.trim();
      final preliminaryBanners = effectiveBannerCodes;
      final preliminaryPages = <String, List<Map<String, dynamic>>>{};
      var candidates = cachedAuthCandidates ?? [authContext];
      var preferredFingerprints = <String>{};
      if (!useNewestCacheAccount &&
          normalizedPreferredUid != null &&
          normalizedPreferredUid.isNotEmpty &&
          candidates.length > 1) {
        preferredFingerprints = await database.wishAuthBindingDao
            .fingerprintsForUid(normalizedPreferredUid);
        if (preferredFingerprints.isNotEmpty) {
          candidates = [...candidates]
            ..sort((left, right) {
              final leftPreferred = preferredFingerprints.contains(
                _authkeyFingerprint(left),
              );
              final rightPreferred = preferredFingerprints.contains(
                _authkeyFingerprint(right),
              );
              if (leftPreferred == rightPreferred) return 0;
              return leftPreferred ? -1 : 1;
            });
        }
      }
      Object? lastCredentialError;
      var validatedCandidate = false;
      WishAuthContext? firstValidCandidate;
      Map<String, List<Map<String, dynamic>>>? firstValidPages;
      String? firstValidUid;
      for (final candidate in candidates) {
        final candidatePages = <String, List<Map<String, dynamic>>>{};
        String? candidateUid;
        try {
          for (final bCode in preliminaryBanners) {
            cancellationToken?.throwIfCancelled();
            final probeList = await gachaClient.fetchPage(
              authContext: candidate,
              gachaType: bCode,
              endId: '0',
              size: 20,
              page: 1,
            );
            candidatePages[bCode] = probeList;
            if (probeList.isNotEmpty) {
              final firstUid = probeList.first['uid']?.toString().trim();
              if (firstUid != null && firstUid.isNotEmpty) {
                candidateUid = firstUid;
                break;
              }
            }
          }
          firstValidCandidate ??= candidate;
          firstValidPages ??= candidatePages;
          firstValidUid ??= candidateUid;

          if (useNewestCacheAccount) {
            if (candidateUid == null || candidateUid.isEmpty) {
              throw const AccountIdentityUnavailableException();
            }
            if (rejectAccountUid != null &&
                candidateUid == rejectAccountUid.trim()) {
              throw const NoNewAccountDetectedException();
            }
            authContext = candidate;
            discoveredUid = candidateUid;
            preliminaryPages.addAll(candidatePages);
            validatedCandidate = true;
            break;
          }

          final matchesPreferred =
              normalizedPreferredUid == null ||
              normalizedPreferredUid.isEmpty ||
              candidateUid == normalizedPreferredUid ||
              (candidateUid == null &&
                  preferredFingerprints.contains(
                    _authkeyFingerprint(candidate),
                  ));
          if (matchesPreferred) {
            authContext = candidate;
            discoveredUid = candidateUid;
            preliminaryPages.addAll(candidatePages);
            validatedCandidate = true;
            break;
          }
        } on AuthkeyExpiredException catch (error) {
          lastCredentialError = error;
        } on AuthkeyInvalidException catch (error) {
          lastCredentialError = error;
        } on GachaApiException catch (error) {
          // A stale cache entry may carry obsolete request parameters even
          // when its authkey-shaped value is present. Try the next candidate.
          lastCredentialError = error;
        }
      }
      if (!validatedCandidate &&
          !useNewestCacheAccount &&
          firstValidCandidate != null) {
        if (normalizedPreferredUid != null &&
            normalizedPreferredUid.isNotEmpty &&
            firstValidUid != null &&
            firstValidUid != normalizedPreferredUid) {
          throw const SelectedAccountUnavailableException();
        }
        authContext = firstValidCandidate;
        discoveredUid = firstValidUid;
        preliminaryPages.addAll(firstValidPages!);
        validatedCandidate = true;
      }
      if (!validatedCandidate) {
        if (lastCredentialError != null) throw lastCredentialError;
        throw const AuthkeyInvalidException();
      }
      final validatedAuthContext = authContext!;
      if (discoveredUid != null && discoveredUid.isNotEmpty) {
        await database.wishAuthBindingDao.remember(
          gameId: profile.gameId,
          fingerprint: _authkeyFingerprint(validatedAuthContext),
          uid: discoveredUid,
          validatedAt: DateTime.now().toUtc(),
        );
      }

      cancellationToken?.throwIfCancelled();

      // 3. Resolve Account
      if (discoveredUid != null && discoveredUid.isNotEmpty) {
        final resolvedServer = inferServerFromUid(
          discoveredUid,
          regionCode: validatedAuthContext.additionalParams['region'],
          gameId: profile.gameId,
        );
        final existing = await accountRepository.getAccountByUid(
          discoveredUid,
          gameId: profile.gameId,
        );
        if (existing != null) {
          if (existing.server != resolvedServer) {
            final generatedLabel = 'UID $discoveredUid (${existing.server})';
            targetAccount = existing.copyWith(
              server: resolvedServer,
              label: existing.label == generatedLabel
                  ? 'UID $discoveredUid ($resolvedServer)'
                  : existing.label,
            );
            await accountRepository.updateAccount(targetAccount);
          } else {
            targetAccount = existing;
          }
        } else {
          final activeBeforeCreation = await accountRepository
              .getActiveAccount();
          targetAccount = Account(
            gameId: profile.gameId,
            internalId: GameAccountKey(
              gameId: profile.gameId,
              uid: discoveredUid,
            ).internalId,
            uid: discoveredUid,
            server: resolvedServer,
            label: 'UID $discoveredUid ($resolvedServer)',
            createdAt: DateTime.now(),
            lastUsedAt: DateTime.now(),
          );
          await accountRepository.createAccount(targetAccount);
          if (activeBeforeCreation == null) {
            await accountRepository.setActiveAccount(targetAccount.internalId);
          }
        }
      } else {
        // Fallback to currently active account if no wishes returned or UID unavailable
        final active = await accountRepository.getActiveAccount();
        if (active != null && active.gameId == profile.gameId) {
          targetAccount = active;
        } else {
          throw const AccountIdentityUnavailableException();
        }
      }

      // 4. Create Import Session
      sessionId = 'import_session_${DateTime.now().millisecondsSinceEpoch}';
      await database.importSessionDao.insertSession(
        ImportSessionsTableCompanion(
          id: Value(sessionId),
          accountId: Value(targetAccount.internalId),
          source: const Value('automatic'),
          sourceLang: Value(validatedAuthContext.lang),
          startedAt: Value(sessionStartTime),
          status: const Value('in_progress'),
        ),
      );

      int totalPagesFetched = 0;
      final bannerTerminationReasons = <String, String>{};
      final bannerPagesFetched = <String, int>{};
      final bannerInserted = <String, int>{};
      var incrementalBanners = 0;
      var fullScanBanners = 0;
      final unresolvedGapIds = <String>{};
      final exhaustedRemoteOldestTimes = <DateTime>[];
      final priorSessions = await database.importSessionDao
          .getSessionsForAccount(targetAccount.internalId);
      final canBootstrapLegacyEvidence = priorSessions.any(
        (entry) =>
            entry.id != sessionId &&
            entry.source == 'automatic' &&
            entry.status == 'completed' &&
            entry.recordsDetected > 0,
      );

      // 5. Resolve authentic server region and paginate through each banner across the full remote window
      final serverRegion = ServerRegion.resolve(
        accountServer: targetAccount.server,
        regionCode: validatedAuthContext.additionalParams['region'],
        uid: discoveredUid ?? targetAccount.uid,
        gameId: profile.gameId,
      );

      for (int bIndex = 0; bIndex < effectiveBannerCodes.length; bIndex++) {
        cancellationToken?.throwIfCancelled();
        final bCode = effectiveBannerCodes[bIndex];
        final pagesBeforeBanner = totalPagesFetched;
        final bannerName = GachaResponseMapper.bannerDisplayName(
          bCode,
          profile: profile,
        );
        var checkpoint = await database.wishSyncDao.getCheckpoint(
          accountId: targetAccount.internalId,
          gachaType: bCode,
        );
        var manifestIds = await database.wishSyncDao.getManifestIds(
          accountId: targetAccount.internalId,
          gachaType: bCode,
        );
        if (checkpoint == null && canBootstrapLegacyEvidence) {
          final legacyEvidence = await database.wishSyncDao
              .getLocalWishEvidence(
                accountId: targetAccount.internalId,
                gachaType: bCode,
              );
          if (legacyEvidence.isNotEmpty) {
            final recoveredAt = DateTime.now().toUtc();
            await database.wishSyncDao.upsertManifestEntries(
              legacyEvidence
                  .map(
                    (wish) => WishSyncManifestTableCompanion(
                      accountId: Value(targetAccount!.internalId),
                      gachaType: Value(bCode),
                      externalWishId: Value(wish.externalWishId!),
                      wishTime: Value(wish.time),
                      firstObservedAt: Value(recoveredAt),
                      lastObservedAt: Value(recoveredAt),
                    ),
                  )
                  .toList(growable: false),
            );
            manifestIds = await database.wishSyncDao.getManifestIds(
              accountId: targetAccount.internalId,
              gachaType: bCode,
            );
            final manifestSet = manifestIds.toSet();
            final coveredEvidence = legacyEvidence
                .where((wish) => manifestSet.contains(wish.externalWishId))
                .toList(growable: false);
            if (coveredEvidence.isNotEmpty) {
              final newest = coveredEvidence.first;
              final oldest = coveredEvidence.last;
              await database.wishSyncDao.upsertCheckpoint(
                WishSyncCheckpointsTableCompanion(
                  accountId: Value(targetAccount.internalId),
                  gachaType: Value(bCode),
                  anchorWishId: Value(newest.externalWishId),
                  anchorWishTime: Value(newest.time),
                  oldestRemoteWishId: Value(oldest.externalWishId),
                  oldestRemoteWishTime: Value(oldest.time),
                  lastSuccessfulSyncAt: Value(recoveredAt),
                  lastFullScanAt: Value(recoveredAt),
                  remoteWindowExhausted: const Value(true),
                  knownRemoteCount: Value(manifestIds.length),
                  manifestDigest: Value(_manifestDigest(manifestIds)),
                  incrementalRuns: const Value(0),
                  unresolvedGapCount: const Value(0),
                ),
              );
              checkpoint = await database.wishSyncDao.getCheckpoint(
                accountId: targetAccount.internalId,
                gachaType: bCode,
              );
            }
          }
        }
        final manifestSet = manifestIds.toSet();
        final storedDigest = checkpoint?.manifestDigest;
        final digestMatches =
            storedDigest != null &&
            storedDigest == _manifestDigest(manifestIds);
        final missingBefore = await database.wishSyncDao.getMissingLocalWishIds(
          accountId: targetAccount.internalId,
          gachaType: bCode,
        );
        final unresolvedGapEvidenceMatches =
            missingBefore.isNotEmpty &&
            checkpoint?.unresolvedGapDigest == _manifestDigest(missingBefore) &&
            checkpoint?.unresolvedGapCount == missingBefore.length;
        final now = DateTime.now().toUtc();
        final syncPlan = WishSyncPolicy.plan(
          fullRescanRequested: fullRescan,
          hasCheckpoint: checkpoint != null,
          remoteWindowWasExhausted: checkpoint?.remoteWindowExhausted ?? false,
          lastFullScanAt: checkpoint?.lastFullScanAt,
          manifestDigestMatches: digestMatches,
          knownManifestCount: manifestIds.length,
          missingLocalWishCount: missingBefore.length,
          unresolvedGapEvidenceMatches: unresolvedGapEvidenceMatches,
          now: now,
        );

        String endId = '0';
        int page = 1;
        bool bannerHasMore = true;
        bool remoteWindowExhausted = false;
        bool anchorFound = false;
        bool stoppedAtVerifiedCheckpoint = false;
        int knownOverlap = 0;
        DateTime? previousRemoteTime;
        final seenIds = <String>{};
        final bannerWishes = <Wish>[];

        while (bannerHasMore) {
          cancellationToken?.throwIfCancelled();

          onProgress?.call(
            ImportProgress(
              stage: 'downloading',
              currentBannerCode: bCode,
              currentBannerName: bannerName,
              pagesFetched: totalPagesFetched + page,
              itemsFetched: collectedWishes.length,
              progressFraction:
                  (bIndex / effectiveBannerCodes.length) +
                  ((page / 20.0).clamp(0.0, 0.9) / effectiveBannerCodes.length),
              message: 'Downloading $bannerName (Page $page)...',
            ),
          );

          final pageItems = page == 1 && preliminaryPages.containsKey(bCode)
              ? preliminaryPages[bCode]!
              : await gachaClient.fetchPage(
                  authContext: validatedAuthContext,
                  gachaType: bCode,
                  endId: endId,
                  size: 20,
                  page: page,
                );
          totalPagesFetched++;

          if (pageItems.isEmpty) {
            remoteWindowExhausted = true;
            bannerHasMore = false;
            break;
          }

          if (page > 2000) {
            throw StateError(
              'Remote pagination exceeded the safety limit for banner $bCode.',
            );
          }

          final pageIds = pageItems
              .map((raw) => raw['id']?.toString() ?? '')
              .toList(growable: false);
          if (pageIds.any((id) => id.isEmpty)) {
            throw StateError(
              'HoYoverse returned a wish without an official ID for banner $bCode.',
            );
          }
          if (pageIds.last == endId || pageIds.any(seenIds.contains)) {
            throw StateError(
              'HoYoverse pagination repeated a cursor or wish ID for banner $bCode.',
            );
          }
          for (final raw in pageItems) {
            final uid = raw['uid']?.toString().trim();
            if (discoveredUid != null && uid != discoveredUid) {
              throw StateError(
                'HoYoverse returned mixed account data while synchronizing banner $bCode.',
              );
            }
          }

          final pageWishes = pageItems.map((raw) {
            return GachaResponseMapper.mapRawItemToWish(
              raw: raw,
              accountInternalId: targetAccount!.internalId,
              importSessionId: sessionId!,
              region: serverRegion,
              rawLang: validatedAuthContext.lang,
              profile: profile,
              requestedPool: bCode,
            );
          }).toList();

          for (final wish in pageWishes) {
            if (previousRemoteTime != null &&
                wish.time.isAfter(previousRemoteTime)) {
              throw StateError(
                'HoYoverse returned wishes out of newest-to-oldest order for banner $bCode.',
              );
            }
            previousRemoteTime = wish.time;
            final wishId = wish.externalWishId!;
            seenIds.add(wishId);

            if (syncPlan.isIncremental) {
              if (!anchorFound && wishId == checkpoint!.anchorWishId) {
                anchorFound = true;
              }
              if (anchorFound) {
                if (!manifestSet.contains(wishId)) {
                  // The remote history changed inside previously verified coverage.
                  // Continue to the end and rebuild evidence instead of trusting the anchor.
                  anchorFound = false;
                  knownOverlap = 0;
                } else {
                  knownOverlap++;
                }
              }
            }
          }

          collectedWishes.addAll(pageWishes);
          bannerWishes.addAll(pageWishes);

          if (syncPlan.isIncremental &&
              anchorFound &&
              knownOverlap >= syncPlan.requiredKnownOverlap) {
            stoppedAtVerifiedCheckpoint = true;
            bannerHasMore = false;
            break;
          }

          endId = pageItems.last['id'].toString();
          page++;

          if (gachaClient.requestDelay > Duration.zero) {
            await Future.delayed(gachaClient.requestDelay);
          }
        }

        final performedFullScan = !stoppedAtVerifiedCheckpoint;
        if (performedFullScan) {
          fullScanBanners++;
        } else {
          incrementalBanners++;
        }

        onProgress?.call(
          ImportProgress(
            stage: 'saving',
            currentBannerCode: bCode,
            currentBannerName: bannerName,
            pagesFetched: totalPagesFetched,
            itemsFetched: collectedWishes.length,
            progressFraction: (bIndex + 0.95) / effectiveBannerCodes.length,
            message: 'Validating and saving $bannerName...',
          ),
        );

        final bannerInsertResult = await wishRepository.insertMany(
          bannerWishes,
        );
        bannerPagesFetched[bCode] = totalPagesFetched - pagesBeforeBanner;
        bannerInserted[bCode] = bannerInsertResult.inserted;
        insertedCount += bannerInsertResult.inserted;
        duplicateCount += bannerInsertResult.duplicates;
        conflictCount += bannerInsertResult.conflicts;
        conflictDetails.addAll(bannerInsertResult.conflictDetails);

        final observedAt = DateTime.now().toUtc();
        await database.wishSyncDao.upsertManifestEntries(
          bannerWishes
              .map(
                (wish) => WishSyncManifestTableCompanion(
                  accountId: Value(targetAccount!.internalId),
                  gachaType: Value(bCode),
                  externalWishId: Value(wish.externalWishId!),
                  wishTime: Value(wish.time),
                  firstObservedAt: Value(observedAt),
                  lastObservedAt: Value(observedAt),
                ),
              )
              .toList(growable: false),
        );

        final updatedManifestIds = await database.wishSyncDao.getManifestIds(
          accountId: targetAccount.internalId,
          gachaType: bCode,
        );
        final missingAfter = await database.wishSyncDao.getMissingLocalWishIds(
          accountId: targetAccount.internalId,
          gachaType: bCode,
        );
        unresolvedGapIds.addAll(missingAfter);

        final newest = bannerWishes.firstOrNull;
        final oldest = remoteWindowExhausted ? bannerWishes.lastOrNull : null;
        await database.wishSyncDao.upsertCheckpoint(
          WishSyncCheckpointsTableCompanion(
            accountId: Value(targetAccount.internalId),
            gachaType: Value(bCode),
            anchorWishId: Value(
              newest?.externalWishId ?? checkpoint?.anchorWishId,
            ),
            anchorWishTime: Value(newest?.time ?? checkpoint?.anchorWishTime),
            oldestRemoteWishId: Value(
              oldest?.externalWishId ?? checkpoint?.oldestRemoteWishId,
            ),
            oldestRemoteWishTime: Value(
              oldest?.time ?? checkpoint?.oldestRemoteWishTime,
            ),
            lastSuccessfulSyncAt: Value(observedAt),
            lastFullScanAt: Value(
              performedFullScan && remoteWindowExhausted
                  ? observedAt
                  : checkpoint?.lastFullScanAt,
            ),
            remoteWindowExhausted: Value(
              remoteWindowExhausted ||
                  (checkpoint?.remoteWindowExhausted ?? false),
            ),
            knownRemoteCount: Value(updatedManifestIds.length),
            manifestDigest: Value(_manifestDigest(updatedManifestIds)),
            incrementalRuns: Value(
              stoppedAtVerifiedCheckpoint
                  ? (checkpoint?.incrementalRuns ?? 0) + 1
                  : 0,
            ),
            unresolvedGapDigest: Value(
              missingAfter.isEmpty ? null : _manifestDigest(missingAfter),
            ),
            unresolvedGapCount: Value(missingAfter.length),
          ),
        );
        if (remoteWindowExhausted && bannerWishes.isNotEmpty) {
          exhaustedRemoteOldestTimes.add(bannerWishes.last.time);
        }

        bannerTerminationReasons[bCode] = stoppedAtVerifiedCheckpoint
            ? 'Incremental sync stopped after ${syncPlan.requiredKnownOverlap} verified known wishes'
            : 'Full remote window scanned (${syncPlan.reason})';

        // Polite rate limit delay across banner boundaries
        if (bIndex < effectiveBannerCodes.length - 1 &&
            gachaClient.requestDelay > Duration.zero) {
          await Future.delayed(gachaClient.requestDelay);
        }
      }

      // Check cancellation strictly before writing to database
      cancellationToken?.throwIfCancelled();

      // 6. Finalize the completed synchronization session.
      onProgress?.call(
        ImportProgress(
          stage: 'saving',
          itemsFetched: collectedWishes.length,
          progressFraction: 0.95,
          message: 'Finalizing synchronization checkpoints...',
        ),
      );

      var preservedHistoricalWishes = 0;
      if (exhaustedRemoteOldestTimes.isNotEmpty) {
        final oldestConfirmedRemoteTime = exhaustedRemoteOldestTimes.reduce(
          (left, right) => left.isBefore(right) ? left : right,
        );
        preservedHistoricalWishes = await database.wishSyncDao
            .countLocalWishesOlderThan(
              accountId: targetAccount.internalId,
              oldestRemoteTime: oldestConfirmedRemoteTime,
            );
      }

      // 7. Finalize Import Session
      await database.importSessionDao.updateSession(
        ImportSessionsTableCompanion(
          id: Value(sessionId),
          accountId: Value(targetAccount.internalId),
          source: const Value('automatic'),
          startedAt: Value(sessionStartTime),
          completedAt: Value(DateTime.now()),
          recordsDetected: Value(collectedWishes.length),
          recordsAdded: Value(insertedCount),
          duplicates: Value(duplicateCount),
          conflicts: Value(conflictCount),
          status: const Value('completed'),
        ),
      );

      // A completed session is only reported after SQLite has verified the
      // committed state and copied every currently available WAL frame into
      // the main database. This validation is independent from the optional
      // backup preference: disabling backups never disables data checks.
      await database.verifyCommittedState();
      await database.checkpointWal();

      if (insertedCount > 0 &&
          (settings?.isAutoBackupEnabled ?? true) &&
          backupRepository != null) {
        onProgress?.call(
          ImportProgress(
            stage: 'backing_up',
            itemsFetched: collectedWishes.length,
            progressFraction: 0.98,
            message: 'Verifying the import and creating its recovery point...',
          ),
        );
        try {
          await backupRepository!.createSnapshot(
            type: BackupType.afterImport,
            note: 'Verified recovery point after successful HoYoverse import',
          );
          postImportBackupVerified = true;
        } catch (error) {
          // The committed import remains valid. Startup recovery will retry the
          // missing post-import snapshot without downloading the wishes again.
          backupWarning = LogSanitizer.sanitize(error.toString());
        }
      }

      if (activateResolvedAccount) {
        await accountRepository.setActiveAccount(targetAccount.internalId);
      }

      onProgress?.call(
        ImportProgress(
          stage: 'completed',
          itemsFetched: collectedWishes.length,
          progressFraction: 1.0,
          message: 'Sync complete: $insertedCount new wishes added!',
        ),
      );

      return ImportResult(
        detected: collectedWishes.length,
        inserted: insertedCount,
        duplicates: duplicateCount,
        conflicts: conflictCount,
        conflictDetails: conflictDetails,
        account: targetAccount,
        bannerTerminationReasons: bannerTerminationReasons,
        bannerPagesFetched: bannerPagesFetched,
        bannerInserted: bannerInserted,
        pagesFetched: totalPagesFetched,
        incrementalBanners: incrementalBanners,
        fullScanBanners: fullScanBanners,
        preservedBeyondRemoteWindow: preservedHistoricalWishes,
        unresolvedHistoricalGaps: unresolvedGapIds.length,
        requestedAccountUid: normalizedPreferredUid,
        postImportBackupVerified: postImportBackupVerified,
        backupWarning: backupWarning,
      );
    } catch (e) {
      // Mark import session as failed or cancelled in SQLite if session was initiated
      if (sessionId != null) {
        try {
          await database.importSessionDao.updateSession(
            ImportSessionsTableCompanion(
              id: Value(sessionId),
              accountId: Value(targetAccount?.internalId ?? ''),
              source: const Value('automatic'),
              startedAt: Value(sessionStartTime),
              completedAt: Value(DateTime.now()),
              recordsDetected: Value(collectedWishes.length),
              recordsAdded: Value(insertedCount),
              duplicates: Value(duplicateCount),
              conflicts: Value(conflictCount),
              status: Value(
                e is ImportCancelledException ? 'cancelled' : 'failed',
              ),
              errorSummary: Value(LogSanitizer.sanitize(e.toString())),
            ),
          );
        } catch (_) {}
      }

      // Preserve typed domain exceptions while strictly sanitizing any log strings
      if (e is AuthkeyExpiredException ||
          e is AuthkeyInvalidException ||
          e is WebCacheNotFoundException ||
          e is WishUrlNotFoundException ||
          e is AccountIdentityUnavailableException ||
          e is NoNewAccountDetectedException ||
          e is SelectedAccountUnavailableException ||
          e is ImportCancelledException) {
        rethrow;
      }
      if (e is ImportNetworkException) {
        throw ImportNetworkException(
          LogSanitizer.sanitize(e.message),
          cause: e.cause,
        );
      }
      if (e is GachaApiException) {
        throw GachaApiException(
          retcode: e.retcode,
          message: LogSanitizer.sanitize(e.message),
        );
      }

      // Any other exception: never allow authkey in exception messages
      final safeError = LogSanitizer.sanitize(e.toString());
      throw Exception(safeError);
    } finally {
      // Security lifecycle hygiene: authContext is scoped strictly to this operation;
      // reference is dropped immediately for garbage collection (never persisted, never logged).
      authContext = null;
    }
  }

  String _manifestDigest(Iterable<String> ids) {
    final ordered = ids.toList(growable: false)..sort();
    return sha256.convert(utf8.encode(ordered.join('\n'))).toString();
  }

  String _authkeyFingerprint(WishAuthContext context) =>
      sha256.convert(utf8.encode(context.authkey)).toString();
}

class AccountIdentityUnavailableException implements Exception {
  final String message;

  const AccountIdentityUnavailableException([
    this.message = 'Gachy could not identify the account from Wish History. Open Genshin Impact with the account you want to add, open Wishes, then open Wish History and try again.',
  ]);

  @override
  String toString() => message;
}

class SelectedAccountUnavailableException implements Exception {
  final String message;

  const SelectedAccountUnavailableException([
    this.message = 'The newest valid Wish History belongs to another account. Use Add account to import it, or reopen Wish History on the selected account.',
  ]);

  @override
  String toString() => message;
}

class NoNewAccountDetectedException implements Exception {
  final String message;

  const NoNewAccountDetectedException([
    this.message = 'Wish History still belongs to the selected account. Open Wish History on the other Genshin account, wait for it to load, then try again.',
  ]);

  @override
  String toString() => message;
}
