import 'dart:convert';

import '../../../domain/models/backup_record.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../mock_data.dart';

class MockBackupRepository implements BackupRepository {
  final List<BackupRecord> _snapshots = List.from(MockData.initialSnapshots);

  @override
  Future<List<BackupRecord>> getSnapshots() async {
    return List.unmodifiable(_snapshots);
  }

  @override
  Future<BackupRecord> createSnapshot({
    required BackupType type,
    String? note,
  }) async {
    final record = BackupRecord(
      id: 'snap_${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      type: type,
      accountsCount: 2,
      wishesCount: 2482,
      fileSizeBytes: 248000,
      note: note ?? 'Safety snapshot',
    );
    _snapshots.insert(0, record);
    return record;
  }

  @override
  Future<BackupRecord?> ensurePostImportSnapshot() async => null;

  @override
  Future<void> restoreSnapshot(String snapshotId) async {
    // In mock, verifies snapshot exists and completes cleanly
    final exists = _snapshots.any((s) => s.id == snapshotId);
    if (!exists) {
      throw Exception('Snapshot not found: $snapshotId');
    }
  }

  @override
  Future<void> deleteSnapshot(String snapshotId) async {
    _snapshots.removeWhere((s) => s.id == snapshotId);
  }

  @override
  Future<String> exportBackupJson() async {
    final wishes = MockData.generateMockWishes();
    final map = {
      'format': 'WishiBackup',
      'version': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'appVersion': '1.0.0-preview',
      'accounts': MockData.initialAccounts.map((a) => a.toJson()).toList(),
      'wishes': wishes.map((w) => w.toJson()).toList(),
      'planner': MockData.initialTargets
          .map(
            (t) => {
              'id': t.id,
              'accountId': t.accountId,
              'name': t.name,
              'itemType': t.itemType.name,
              'desiredState': t.desiredState,
              'priority': t.priority.name,
              'estimatedDate': t.estimatedDate.toIso8601String(),
            },
          )
          .toList(),
      'settings': MockData.initialSettings.toJson(),
    };
    return jsonEncode(map);
  }

  @override
  Future<bool> importBackupJson(String jsonContent) async {
    try {
      final decoded = jsonDecode(jsonContent) as Map<String, dynamic>;
      return decoded['format'] == 'WishiBackup';
    } catch (_) {
      return false;
    }
  }
}
