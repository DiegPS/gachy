enum UigfIssueSeverity {
  fatal,
  warning,
  info;

  String get displayName {
    switch (this) {
      case UigfIssueSeverity.fatal:
        return 'Fatal Error';
      case UigfIssueSeverity.warning:
        return 'Warning';
      case UigfIssueSeverity.info:
        return 'Information';
    }
  }
}

class UigfValidationIssue {
  final UigfIssueSeverity severity;
  final String code;
  final String message;
  final String path;

  const UigfValidationIssue({
    required this.severity,
    required this.code,
    required this.message,
    required this.path,
  });

  @override
  String toString() =>
      '[${severity.name.toUpperCase()}] $path ($code): $message';
}

class UigfValidationResult {
  final bool isValid; // True if there are 0 fatal issues
  final List<UigfValidationIssue> issues;
  final int totalAccountsFound;
  final int totalWishesFound;
  final int totalUgcFound;
  final int unresolvedItemIdCount;

  const UigfValidationResult({
    required this.isValid,
    required this.issues,
    this.totalAccountsFound = 0,
    this.totalWishesFound = 0,
    this.totalUgcFound = 0,
    this.unresolvedItemIdCount = 0,
  });

  int get fatalCount =>
      issues.where((i) => i.severity == UigfIssueSeverity.fatal).length;
  int get warningCount =>
      issues.where((i) => i.severity == UigfIssueSeverity.warning).length;
  int get infoCount =>
      issues.where((i) => i.severity == UigfIssueSeverity.info).length;

  List<UigfValidationIssue> get fatalIssues =>
      issues.where((i) => i.severity == UigfIssueSeverity.fatal).toList();
  List<UigfValidationIssue> get warnings =>
      issues.where((i) => i.severity == UigfIssueSeverity.warning).toList();
}
