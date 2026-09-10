import 'package:flutter/material.dart';

import '../../../../domain/models/pity_status.dart';
import '../../../../data/reference/banner_entry.dart';
import '../../../../ui/components/app_bento_row.dart';
import '../../../../ui/components/app_banner_card.dart';

class SecondaryBannersRow extends StatelessWidget {
  final BannerPityInfo weaponPity;
  final BannerPityInfo standardPity;
  final VoidCallback? onOpenWishes;
  final VoidCallback? onConfigureFatePoints;
  final BannerEntry? weaponBanner;

  const SecondaryBannersRow({
    super.key,
    required this.weaponPity,
    required this.standardPity,
    this.onOpenWishes,
    this.onConfigureFatePoints,
    this.weaponBanner,
  });

  @override
  Widget build(BuildContext context) {
    final weapon = AppBannerCard(
      pityInfo: weaponPity,
      onTap: onOpenWishes,
      onConfigureFatePoints: onConfigureFatePoints,
      featuredItemId: weaponBanner?.featuredItemId,
      featuredItemName: weaponBanner?.featuredName,
      secondaryFeaturedItemId: weaponBanner?.secondaryFeaturedItemId,
      secondaryFeaturedItemName: weaponBanner?.secondaryFeaturedName,
    );
    final standard = AppBannerCard(pityInfo: standardPity, onTap: onOpenWishes);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 920) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [weapon, const SizedBox(height: 16), standard],
          );
        }
        return AppBentoRow(
          left: weapon,
          right: standard,
          leftFlex: 3,
          rightFlex: 2,
        );
      },
    );
  }
}
