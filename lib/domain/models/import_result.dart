import 'account.dart';
import 'wish.dart';

class WishConflict {
  final String externalWishId;
  final Wish existingWish;
  final Wish incomingWish;
  final String reason;

  const WishConflict({
    required this.externalWishId,
    required this.existingWish,
    required this.incomingWish,
    required this.reason,
  });
}

class ImportResult {
  final int detected;
  final int inserted;
  final int duplicates;
  final int conflicts;
  final List<WishConflict> conflictDetails;
  final Account? account;
  final Map<String, String> bannerTerminationReasons;
  final Map<String, int> bannerPagesFetched;
  final Map<String, int> bannerInserted;
  final int pagesFetched;
  final int incrementalBanners;
  final int fullScanBanners;
  final int preservedBeyondRemoteWindow;
  final int unresolvedHistoricalGaps;
  final String? requestedAccountUid;
  final bool postImportBackupVerified;
  final String? backupWarning;

  const ImportResult({
    this.detected = 0,
    this.inserted = 0,
    this.duplicates = 0,
    this.conflicts = 0,
    this.conflictDetails = const [],
    this.account,
    this.bannerTerminationReasons = const {},
    this.bannerPagesFetched = const {},
    this.bannerInserted = const {},
    this.pagesFetched = 0,
    this.incrementalBanners = 0,
    this.fullScanBanners = 0,
    this.preservedBeyondRemoteWindow = 0,
    this.unresolvedHistoricalGaps = 0,
    this.requestedAccountUid,
    this.postImportBackupVerified = false,
    this.backupWarning,
  });

  bool get synchronizedDifferentAccount =>
      requestedAccountUid != null &&
      account?.uid != null &&
      requestedAccountUid!.trim() != account!.uid.trim();

  int get totalFound => detected;
  int get newImported => inserted;

  ImportResult copyWith({
    int? detected,
    int? inserted,
    int? duplicates,
    int? conflicts,
    List<WishConflict>? conflictDetails,
    Account? account,
    Map<String, String>? bannerTerminationReasons,
    Map<String, int>? bannerPagesFetched,
    Map<String, int>? bannerInserted,
    int? pagesFetched,
    int? incrementalBanners,
    int? fullScanBanners,
    int? preservedBeyondRemoteWindow,
    int? unresolvedHistoricalGaps,
    String? requestedAccountUid,
    bool? postImportBackupVerified,
    String? backupWarning,
  }) {
    return ImportResult(
      detected: detected ?? this.detected,
      inserted: inserted ?? this.inserted,
      duplicates: duplicates ?? this.duplicates,
      conflicts: conflicts ?? this.conflicts,
      conflictDetails: conflictDetails ?? this.conflictDetails,
      account: account ?? this.account,
      bannerTerminationReasons:
          bannerTerminationReasons ?? this.bannerTerminationReasons,
      bannerPagesFetched: bannerPagesFetched ?? this.bannerPagesFetched,
      bannerInserted: bannerInserted ?? this.bannerInserted,
      pagesFetched: pagesFetched ?? this.pagesFetched,
      incrementalBanners: incrementalBanners ?? this.incrementalBanners,
      fullScanBanners: fullScanBanners ?? this.fullScanBanners,
      preservedBeyondRemoteWindow:
          preservedBeyondRemoteWindow ?? this.preservedBeyondRemoteWindow,
      unresolvedHistoricalGaps:
          unresolvedHistoricalGaps ?? this.unresolvedHistoricalGaps,
      requestedAccountUid: requestedAccountUid ?? this.requestedAccountUid,
      postImportBackupVerified:
          postImportBackupVerified ?? this.postImportBackupVerified,
      backupWarning: backupWarning ?? this.backupWarning,
    );
  }

  @override
  String toString() =>
      'ImportResult(detected: $detected, inserted: $inserted, duplicates: $duplicates, conflicts: $conflicts, pages: $pagesFetched, incremental: $incrementalBanners, full: $fullScanBanners, preservedHistorical: $preservedBeyondRemoteWindow, gaps: $unresolvedHistoricalGaps, backupVerified: $postImportBackupVerified, backupWarning: ${backupWarning == null ? "none" : "present"}, account: ${account?.maskedUid ?? "none"}, requestedAccount: ${requestedAccountUid == null ? "none" : "masked"}, bannerPages: $bannerPagesFetched, bannerInserted: $bannerInserted, terminationReasons: $bannerTerminationReasons)';
}
