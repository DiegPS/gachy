import 'package:flutter_riverpod/flutter_riverpod.dart';

class ImportAlreadyRunningException implements Exception {
  final String activeOwner;

  const ImportAlreadyRunningException(this.activeOwner);

  @override
  String toString() => 'A $activeOwner synchronization is already running.';
}

class ImportExecutionState {
  final String? activeOwner;

  const ImportExecutionState({this.activeOwner});

  bool get isRunning => activeOwner != null;
}

class ImportExecutionGate extends Notifier<ImportExecutionState> {
  @override
  ImportExecutionState build() => const ImportExecutionState();

  bool get isRunning => state.isRunning;

  Future<T> run<T>({
    required String owner,
    required Future<T> Function() operation,
  }) async {
    if (state.activeOwner != null) {
      throw ImportAlreadyRunningException(state.activeOwner!);
    }
    state = ImportExecutionState(activeOwner: owner);
    try {
      return await operation();
    } finally {
      if (ref.mounted) state = const ImportExecutionState();
    }
  }
}

final importExecutionGateProvider =
    NotifierProvider<ImportExecutionGate, ImportExecutionState>(
      ImportExecutionGate.new,
    );
