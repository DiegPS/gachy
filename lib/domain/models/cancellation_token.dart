class ImportCancelledException implements Exception {
  final String message;
  const ImportCancelledException([
    this.message = 'Import operation was cancelled by the user.',
  ]);

  @override
  String toString() => message;
}

/// A lightweight, thread-safe token to signal cancellation to async operations.
class CancellationToken {
  bool _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() {
    _isCancelled = true;
  }

  void throwIfCancelled() {
    if (_isCancelled) {
      throw const ImportCancelledException();
    }
  }
}
