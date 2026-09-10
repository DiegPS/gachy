import '../models/game_asset_binding.dart';

/// Contract for remote sources that provide current reference mappings
/// from canonical item IDs to internal engine asset identifiers (UI_*).
/// Implementations must rely strictly on public static reference dictionaries,
/// with ZERO user, UID, or profile requests.
abstract interface class RemoteAssetIndexSource {
  /// Unique identifier of the remote index source (e.g. 'enka_public_reference', 'amber_archive').
  String get sourceId;

  /// Fetches the latest reference asset index mappings from the remote source.
  /// Returns a validated map of canonical item ID -> [GameAssetBinding],
  /// or null if the source is unavailable, timed out, or returned invalid data.
  Future<Map<String, GameAssetBinding>?> fetchCurrentIndex();
}
