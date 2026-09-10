import 'package:flutter_riverpod/flutter_riverpod.dart';

class ImportAlreadyRunningException implements Exception {
  final String activeOwner;

  const ImportAlreadyRunningException(this.activeOwner);

  @override
  String toString() => 'A $activeOwner synchronization is already running.';
}

class ImportExecutionGate {
  String? _activeOwner;

  bool get isRunning => _activeOwner != null;

  Future<T> run<T>({
    required String owner,
    required Future<T> Function() operation,
  }) async {
    if (_activeOwner != null) {
      throw ImportAlreadyRunningException(_activeOwner!);
    }
    _activeOwner = owner;
    try {
      return await operation();
    } finally {
      _activeOwner = null;
    }
  }
}

final importExecutionGateProvider = Provider<ImportExecutionGate>(
  (ref) => ImportExecutionGate(),
);
