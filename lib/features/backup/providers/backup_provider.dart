import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/backup_record.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../data/repositories/drift/drift_backup_repository.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/importers/uigf/service/uigf_transfer_service.dart';
import '../../../data/reference/reference_data_service.dart';
import '../../../platform/files/local_file_transfer_service.dart';
import '../../wishes/providers/wish_history_provider.dart';
import '../../accounts/providers/account_provider.dart';
import '../../settings/providers/settings_provider.dart';

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return repositoryOrOverride(
    database: db,
    override: ref.watch(repositoryOverridesProvider)?.backups,
    persistent: DriftBackupRepository.new,
  );
});

final uigfTransferServiceProvider = Provider<UigfTransferService?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  if (db == null) return null;
  final wishRepo = ref.watch(wishRepositoryProvider);
  final accountRepo = ref.watch(accountRepositoryProvider);
  final refService = ref.watch(referenceDataServiceProvider);
  return UigfTransferService(
    wishRepository: wishRepo,
    accountRepository: accountRepo,
    database: db,
    referenceDataService: refService,
    backupRepository: ref.watch(backupRepositoryProvider),
  );
});

final localFileTransferServiceProvider = Provider<LocalFileTransferService>(
  (ref) => const LocalFileTransferService(),
);

class BackupState {
  final List<BackupRecord> snapshots;
  final bool isOperating;
  final String? statusMessage;
  final String? errorMessage;

  const BackupState({
    required this.snapshots,
    this.isOperating = false,
    this.statusMessage,
    this.errorMessage,
  });

  BackupState copyWith({
    List<BackupRecord>? snapshots,
    bool? isOperating,
    String? statusMessage,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BackupState(
      snapshots: snapshots ?? this.snapshots,
      isOperating: isOperating ?? this.isOperating,
      statusMessage: statusMessage ?? this.statusMessage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class BackupNotifier extends Notifier<BackupState> {
  late BackupRepository _repository;
  bool _automaticCheckInFlight = false;

  @override
  BackupState build() {
    _repository = ref.watch(backupRepositoryProvider);
    final settings = ref.watch(settingsProvider);

    Future.microtask(() {
      if (ref.mounted) _checkAutomaticSnapshot(settings);
    });

    return const BackupState(snapshots: []);
  }

  Future<void> _checkAutomaticSnapshot(AppSettings settings) async {
    if (_automaticCheckInFlight) return;
    _automaticCheckInFlight = true;
    try {
      await loadSnapshots();
      if (!ref.mounted) return;
      if (!settings.isAutoBackupEnabled) return;

      await _repository.ensurePostImportSnapshot();
      // The repository may create a missing recovery point or prune obsolete
      // automatic slots. Reload in both cases so the UI never shows deleted
      // files until the next application restart.
      await loadSnapshots();
      if (!ref.mounted) return;
      if (!ref.mounted) return;
      state = state.copyWith(clearError: true);
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(errorMessage: '$error');
    } finally {
      _automaticCheckInFlight = false;
    }
  }

  Future<void> loadSnapshots() async {
    final list = await _repository.getSnapshots();
    if (!ref.mounted) return;
    state = state.copyWith(snapshots: list);
  }

  Future<void> createManualSnapshot(String note) async {
    if (state.isOperating) {
      throw StateError('A backup operation is already running.');
    }
    state = state.copyWith(
      isOperating: true,
      statusMessage: 'Creating snapshot...',
    );
    try {
      await _repository.createSnapshot(
        type: BackupType.manual,
        note: note.isNotEmpty ? note : 'User created manual snapshot',
      );
      await loadSnapshots();
      if (!ref.mounted) return;
      state = state.copyWith(
        isOperating: false,
        statusMessage: null,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted) rethrow;
      state = state.copyWith(
        isOperating: false,
        statusMessage: null,
        errorMessage: '$error',
      );
      rethrow;
    }
  }

  Future<void> restoreSnapshot(String snapshotId) async {
    state = state.copyWith(
      isOperating: true,
      statusMessage: 'Restoring snapshot...',
    );
    try {
      await _repository.restoreSnapshot(snapshotId);
      await loadSnapshots();
      if (!ref.mounted) return;
      state = state.copyWith(
        isOperating: false,
        statusMessage: null,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted) rethrow;
      state = state.copyWith(
        isOperating: false,
        statusMessage: null,
        errorMessage: '$error',
      );
      rethrow;
    }
  }

  Future<void> deleteSnapshot(String snapshotId) async {
    await _repository.deleteSnapshot(snapshotId);
    if (!ref.mounted) return;
    await loadSnapshots();
  }
}

final backupProvider = NotifierProvider<BackupNotifier, BackupState>(
  BackupNotifier.new,
);
