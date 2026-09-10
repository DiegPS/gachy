import '../models/visual_asset_type.dart';
import 'visual_asset_origin.dart';

/// Origin adapter for Enka.Network community UI CDN.
class EnkaVisualAssetOrigin implements VisualAssetOrigin {
  final String baseUrl;

  const EnkaVisualAssetOrigin({this.baseUrl = 'https://enka.network/ui/'});

  @override
  String get originId => 'enka';

  @override
  Uri buildUri({
    required String internalAssetName,
    required VisualAssetType type,
  }) {
    final cleanBase = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return Uri.parse('$cleanBase$internalAssetName.png');
  }
}
