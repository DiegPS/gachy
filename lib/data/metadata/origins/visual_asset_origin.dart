import '../models/visual_asset_type.dart';

/// Contract for visual asset origins (CDNs or content mirrors).
/// Represents a provider of raw image files for internal UI_* engine asset identifiers.
abstract interface class VisualAssetOrigin {
  /// Unique identifier of the origin (e.g. 'nanoka', 'project_amber', 'enka').
  String get originId;

  /// Builds the remote URI for the given internal asset name and visual asset type.
  Uri buildUri({
    required String internalAssetName,
    required VisualAssetType type,
  });
}
