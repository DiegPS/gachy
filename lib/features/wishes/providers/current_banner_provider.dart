import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock_provider.dart';
import '../../../data/reference/banner_catalog.dart';
import '../../../data/reference/reference_data_service.dart';
import '../../accounts/providers/account_provider.dart';

/// Character event banners active for the selected account's server.
///
/// Slots 301 and 400 share pity but can promote different characters at the
/// same time, so Overview keeps both instead of treating 301 as the only
/// display banner.
final currentCharacterBannersProvider = FutureProvider<List<BannerEntry>>((
  ref,
) async {
  final activeAccount = ref.watch(activeAccountProvider);
  if (activeAccount == null) return const [];

  final referenceData = ref.watch(referenceDataServiceProvider);
  final now = ref.watch(currentTimeProvider);
  final localBanners = BannerCatalog.findActiveCharacterBannersAt(
    wishTimeUtc: now,
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
  if (localBanners.isNotEmpty) {
    referenceData.initialize(backgroundRefresh: true);
    return localBanners;
  }

  await referenceData.initialize(backgroundRefresh: false);
  return BannerCatalog.findActiveCharacterBannersAt(
    wishTimeUtc: now,
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
});

/// Weapon Event banner active for the selected account's server.
final currentWeaponBannerProvider = FutureProvider<BannerEntry?>((ref) async {
  final activeAccount = ref.watch(activeAccountProvider);
  if (activeAccount == null) return null;

  final referenceData = ref.watch(referenceDataServiceProvider);
  final now = ref.watch(currentTimeProvider);
  final localBanner = BannerCatalog.findActiveBanner(
    wishTimeUtc: now,
    gachaType: '302',
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
  if (localBanner != null) {
    referenceData.initialize(backgroundRefresh: true);
    return localBanner;
  }

  await referenceData.initialize(backgroundRefresh: false);
  return BannerCatalog.findActiveBanner(
    wishTimeUtc: now,
    gachaType: '302',
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
});
