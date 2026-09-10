import '../models/visual_asset_type.dart';
import 'visual_asset_origin.dart';

/// Origin adapter for Project Amber (gi.yatta.moe) CDN.
class ProjectAmberVisualAssetOrigin implements VisualAssetOrigin {
  final String baseUrl;

  const ProjectAmberVisualAssetOrigin({
    this.baseUrl = 'https://gi.yatta.moe/assets/UI/',
  });

  @override
  String get originId => 'project_amber';

  @override
  Uri buildUri({
    required String internalAssetName,
    required VisualAssetType type,
  }) {
    final cleanBase = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return Uri.parse('$cleanBase$internalAssetName.png');
  }
}
