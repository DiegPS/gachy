import '../../data/importers/genshin/log_sanitizer.dart';

class Account {
  final String internalId;
  final String uid;
  final String server;
  final String? nickname;
  final String label;
  final DateTime createdAt;
  final DateTime lastUsedAt;

  const Account({
    required this.internalId,
    required this.uid,
    required this.server,
    this.nickname,
    required this.label,
    required this.createdAt,
    required this.lastUsedAt,
  });

  String get displayName => nickname?.isNotEmpty == true ? nickname! : label;

  /// Returns masked UID (e.g. '600******21') for logs, diagnostics, and test reports
  String get maskedUid => LogSanitizer.maskUid(uid);

  @override
  String toString() =>
      'Account(internalId: ${LogSanitizer.sanitizeUid(internalId)}, uid: $maskedUid, server: $server, label: ${LogSanitizer.sanitizeUid(label)})';

  Account copyWith({
    String? internalId,
    String? uid,
    String? server,
    String? nickname,
    String? label,
    DateTime? createdAt,
    DateTime? lastUsedAt,
  }) {
    return Account(
      internalId: internalId ?? this.internalId,
      uid: uid ?? this.uid,
      server: server ?? this.server,
      nickname: nickname ?? this.nickname,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'internalId': internalId,
    'uid': uid,
    'server': server,
    'nickname': nickname,
    'label': label,
    'createdAt': createdAt.toIso8601String(),
    'lastUsedAt': lastUsedAt.toIso8601String(),
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    internalId: json['internalId'] as String,
    uid: json['uid'] as String,
    server: json['server'] as String,
    nickname: json['nickname'] as String?,
    label: json['label'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    lastUsedAt: DateTime.parse(json['lastUsedAt'] as String),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Account &&
          runtimeType == other.runtimeType &&
          internalId == other.internalId &&
          uid == other.uid &&
          server == other.server &&
          nickname == other.nickname &&
          label == other.label &&
          createdAt == other.createdAt &&
          lastUsedAt == other.lastUsedAt;

  @override
  int get hashCode => Object.hash(
    internalId,
    uid,
    server,
    nickname,
    label,
    createdAt,
    lastUsedAt,
  );
}
