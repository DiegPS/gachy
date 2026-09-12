enum GameId {
  genshinImpact('genshin'),
  honkaiStarRail('star_rail'),
  zenlessZoneZero('zenless');

  const GameId(this.storageKey);

  final String storageKey;

  String get displayName => switch (this) {
    GameId.genshinImpact => 'Genshin Impact',
    GameId.honkaiStarRail => 'Honkai: Star Rail',
    GameId.zenlessZoneZero => 'Zenless Zone Zero',
  };

  static GameId fromStorage(String value) {
    return GameId.values.firstWhere(
      (game) => game.storageKey == value.trim().toLowerCase(),
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown game'),
    );
  }
}

class GameAccountKey {
  const GameAccountKey({required this.gameId, required this.uid});

  final GameId gameId;
  final String uid;

  String get internalId => 'acc_${gameId.storageKey}_${uid.trim()}';

  @override
  bool operator ==(Object other) =>
      other is GameAccountKey &&
      other.gameId == gameId &&
      other.uid.trim() == uid.trim();

  @override
  int get hashCode => Object.hash(gameId, uid.trim());
}
