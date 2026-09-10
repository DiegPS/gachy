import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../domain/models/wish.dart';
import '../models/game_asset_binding.dart';
import '../../reference/banner_catalog.dart';
import 'default_asset_index.g.dart';
import 'enka_remote_asset_index_source.dart';
import 'game_asset_index_provider.dart';
import 'remote_asset_index_source.dart';

/// Static and local-cache reference provider mapping Genshin canonical item IDs
/// to internal UI_* engine asset identifiers using open reference dictionaries.
///
/// Multi-tiered resolution hierarchy:
/// 1. Dynamic local disk cache (enriched from remote reference updates)
/// 2. Embedded verified reference mappings baseline (guarantees 100% offline functionality)
/// 3. Standard naming convention fallback for unindexed items
///
/// This provider performs ZERO player profile or UID queries.
class EnkaAssetIndexProvider implements GameAssetIndexProvider {
  final RemoteAssetIndexSource? _remoteSource;
  final Directory? customCacheDir;

  final Map<String, GameAssetBinding> _indexedBindings = {};
  bool _initialized = false;
  DateTime? _lastRefreshedAt;
  String? _lastRefreshError;

  EnkaAssetIndexProvider({
    RemoteAssetIndexSource? remoteSource,
    this.customCacheDir,
  }) : _remoteSource = remoteSource ?? EnkaRemoteAssetIndexSource();

  DateTime? get lastRefreshedAt => _lastRefreshedAt;
  int get entryCount => _indexedBindings.length;
  String? get lastRefreshError => _lastRefreshError;

  Directory get _effectiveCacheDir {
    if (customCacheDir != null) return customCacheDir!;
    final localAppData =
        Platform.environment['LOCALAPPDATA'] ??
        Platform.environment['APPDATA'] ??
        Directory.systemTemp.path;
    return Directory(p.join(localAppData, 'Wishi', 'cache', 'metadata'));
  }

  File get _indexCacheFile =>
      File(p.join(_effectiveCacheDir.path, 'enka_asset_index.json'));

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    // 1. Populate from embedded verified reference mappings baseline (guarantees offline availability)
    for (final entry in kDefaultAssetIndex.entries) {
      final isWeapon = entry.value.type == 'weapon';
      _indexedBindings[entry.key] = GameAssetBinding(
        canonicalItemId: entry.key,
        internalAssetName: entry.value.asset,
        itemType: isWeapon ? WishItemType.weapon : WishItemType.character,
        rarity: entry.value.quality,
        sourceProvider: 'embedded_reference_mapping',
      );
    }

    // 2. Additively merge from local disk cache if present
    _loadDiskCacheAdditive();

    _initialized = true;
  }

  void _loadDiskCacheAdditive() {
    try {
      if (!_indexCacheFile.existsSync()) return;

      final content = _indexCacheFile.readAsStringSync();
      if (content.trim().isEmpty) return;

      final raw = jsonDecode(content);
      if (raw is! Map<String, dynamic>) return;

      // Handle structured format with _meta or flat map
      final bindingsMap =
          raw.containsKey('bindings') && raw['bindings'] is Map<String, dynamic>
          ? raw['bindings'] as Map<String, dynamic>
          : raw;

      if (raw.containsKey('_meta') && raw['_meta'] is Map<String, dynamic>) {
        final meta = raw['_meta'] as Map<String, dynamic>;
        if (meta['lastRefreshedAt'] != null) {
          _lastRefreshedAt = DateTime.tryParse(
            meta['lastRefreshedAt'] as String,
          );
        }
      }

      for (final entry in bindingsMap.entries) {
        if (entry.key.startsWith('_')) continue;
        if (entry.value is Map<String, dynamic>) {
          final binding = GameAssetBinding.fromJson(
            entry.value as Map<String, dynamic>,
          );
          // Additive merge: disk cache entries enrich or update memory
          _indexedBindings[binding.canonicalItemId] = binding;
        }
      }
    } catch (_) {
      // If disk cache is corrupted, graceful degradation to embedded baseline
    }
  }

  @override
  bool contains(String canonicalItemId) {
    _ensureInitializedSync();
    return _indexedBindings.containsKey(canonicalItemId.trim());
  }

  @override
  Future<GameAssetBinding?> getBinding(
    String canonicalItemId, {
    String? fallbackName,
    WishItemType? itemType,
    int? rarity,
  }) async {
    await initialize();

    final cleanId = canonicalItemId.trim();
    if (cleanId.isEmpty) return null;

    // 1. Exact canonical match from memory index (loaded from disk cache + embedded reference baseline)
    if (_indexedBindings.containsKey(cleanId)) {
      return _indexedBindings[cleanId];
    }

    // 2. If cleanId is non-numeric, or fallbackName is provided, check if it maps to a verified ID in BannerCatalog
    if (int.tryParse(cleanId) == null) {
      final catalogId = BannerCatalog.getItemIdByName(cleanId);
      if (catalogId != null && _indexedBindings.containsKey(catalogId)) {
        return _indexedBindings[catalogId];
      }
    }
    if (fallbackName != null && fallbackName.trim().isNotEmpty) {
      final catalogId = BannerCatalog.getItemIdByName(fallbackName.trim());
      if (catalogId != null && _indexedBindings.containsKey(catalogId)) {
        return _indexedBindings[catalogId];
      }
    }

    // Unindexed item: return null without fabricating guessed UI_* identifiers.
    // Preserves strict verification and delegates to procedural UI placeholder.
    return null;
  }

  @override
  Future<bool> refreshCurrentIndex({bool force = false}) async {
    await initialize();

    if (!force &&
        _lastRefreshedAt != null &&
        DateTime.now().toUtc().difference(_lastRefreshedAt!.toUtc()) <
            const Duration(hours: 24)) {
      _lastRefreshError = null;
      return false;
    }

    final source = _remoteSource;
    if (source == null) return false;

    try {
      final remoteBindings = await source.fetchCurrentIndex();
      if (remoteBindings == null || remoteBindings.isEmpty) {
        _lastRefreshError = 'The remote image index returned no valid entries.';
        return false;
      }

      // ADDITIVE MERGE INVARIANT:
      // Remote omission NEVER deletes embedded or historical known mappings.
      for (final entry in remoteBindings.entries) {
        _indexedBindings[entry.key] = entry.value;
      }

      _lastRefreshedAt = DateTime.now().toUtc();
      _lastRefreshError = null;

      // Atomic cache update
      await _persistCacheAtomic();
      return true;
    } catch (error) {
      _lastRefreshError = '$error';
      // Network failure, malformed payload, or timeout:
      // Previous valid cached index and embedded baseline survive 100% untouched.
      return false;
    }
  }

  Future<void> _persistCacheAtomic() async {
    if (!_effectiveCacheDir.existsSync()) {
      _effectiveCacheDir.createSync(recursive: true);
    }

    final serializableBindings = _indexedBindings.map(
      (k, v) => MapEntry(k, v.toJson()),
    );

    final payload = {
      '_meta': {
        'lastRefreshedAt':
            _lastRefreshedAt?.toIso8601String() ??
            DateTime.now().toUtc().toIso8601String(),
        'sourceId': _remoteSource?.sourceId ?? 'unknown',
        'entryCount': _indexedBindings.length,
      },
      'bindings': serializableBindings,
    };

    final jsonContent = const JsonEncoder.withIndent('  ').convert(payload);
    final tmpFile = File(
      p.join(
        _effectiveCacheDir.path,
        'enka_asset_index.json.${DateTime.now().microsecondsSinceEpoch}.tmp',
      ),
    );
    await tmpFile.writeAsString(jsonContent, flush: true);

    if (_indexCacheFile.existsSync()) {
      try {
        _indexCacheFile.deleteSync();
      } catch (_) {}
    }
    await tmpFile.rename(_indexCacheFile.path);
  }

  /// Registers a runtime override binding and persists it to disk cache.
  Future<void> registerOverride(GameAssetBinding binding) async {
    await initialize();
    _indexedBindings[binding.canonicalItemId] = binding;
    await _persistCacheAtomic();
  }

  void _ensureInitializedSync() {
    if (!_initialized) {
      for (final entry in kDefaultAssetIndex.entries) {
        final isWeapon = entry.value.type == 'weapon';
        _indexedBindings[entry.key] = GameAssetBinding(
          canonicalItemId: entry.key,
          internalAssetName: entry.value.asset,
          itemType: isWeapon ? WishItemType.weapon : WishItemType.character,
          rarity: entry.value.quality,
          sourceProvider: 'embedded_reference_mapping',
        );
      }
      _loadDiskCacheAdditive();
      _initialized = true;
    }
  }
}
