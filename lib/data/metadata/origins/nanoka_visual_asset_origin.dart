import '../models/visual_asset_type.dart';
import 'visual_asset_origin.dart';

/// Origin adapter for Nanoka / Hakush community CDN.
class NanokaVisualAssetOrigin implements VisualAssetOrigin {
  final String baseUrl;

  const NanokaVisualAssetOrigin({
    this.baseUrl = 'https://static.nanoka.cc/gi/UI/',
  });

  @override
  String get originId => 'nanoka';

  @override
  Uri buildUri({
    required String internalAssetName,
    required VisualAssetType type,
  }) {
    final cleanBase = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return Uri.parse('$cleanBase$internalAssetName.webp');
  }
}
