import 'game_id.dart';

/// Minimal cross-game identity shared by every gacha history record.
/// Game-specific models keep their own pity and guarantee fields.
abstract interface class PullRecord {
  GameId get gameId;
  String get recordId;
  String get accountId;
  String? get externalRecordId;
  DateTime get occurredAt;
  String get poolCode;
  String get itemName;
  String? get itemId;
  int get rarity;
}
