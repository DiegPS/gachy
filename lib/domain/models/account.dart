import '../../data/importers/genshin/log_sanitizer.dart';
import '../games/game_id.dart';

class Account {
  final GameId gameId;
  final String internalId;
  final String uid;
  final String server;
  final String? nickname;
  final String label;
  final DateTime createdAt;
  final DateTime lastUsedAt;

  const Account({
    this.gameId = GameId.genshinImpact,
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
    GameId? gameId,
    String? internalId,
    String? uid,
    String? server,
    String? nickname,
    String? label,
    DateTime? createdAt,
    DateTime? lastUsedAt,
  }) {
    return Account(
      gameId: gameId ?? this.gameId,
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
    'gameId': gameId.storageKey,
    'internalId': internalId,
    'uid': uid,
    'server': server,
    'nickname': nickname,
    'label': label,
    'createdAt': createdAt.toIso8601String(),
    'lastUsedAt': lastUsedAt.toIso8601String(),
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    gameId: GameId.fromStorage(json['gameId'] as String),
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
          gameId == other.gameId &&
          internalId == other.internalId &&
          uid == other.uid &&
          server == other.server &&
          nickname == other.nickname &&
          label == other.label &&
          createdAt == other.createdAt &&
          lastUsedAt == other.lastUsedAt;

  @override
  int get hashCode => Object.hash(
    gameId,
    internalId,
    uid,
    server,
    nickname,
    label,
    createdAt,
    lastUsedAt,
  );
}
