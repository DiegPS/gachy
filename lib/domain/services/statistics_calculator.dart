import '../models/wish.dart';
import '../models/banner_type.dart';

class PityDistributionBucket {
  final String label;
  final int count;
  final double percentage;

  const PityDistributionBucket({
    required this.label,
    required this.count,
    required this.percentage,
  });
}

class BannerStatistic {
  final BannerType bannerType;
  final int totalWishes;
  final int fiveStarCount;
  final int fourStarCount;
  final double averagePity;

  const BannerStatistic({
    required this.bannerType,
    required this.totalWishes,
    required this.fiveStarCount,
    required this.fourStarCount,
    required this.averagePity,
  });
}

class StatisticsData {
  final int totalWishes;
  final int totalFiveStars;
  final int totalFourStars;
  final double averageFiveStarPity;
  final int medianPity;
  final int earliestFiveStar;
  final int latestFiveStar;
  final int fiftyFiftyWins;
  final int fiftyFiftyLosses;
  final double winRatePercentage;
  final List<PityDistributionBucket> distributionBuckets;
  final List<BannerStatistic> bannerStatistics;

  const StatisticsData({
    required this.totalWishes,
    required this.totalFiveStars,
    required this.totalFourStars,
    required this.averageFiveStarPity,
    required this.medianPity,
    required this.earliestFiveStar,
    required this.latestFiveStar,
    required this.fiftyFiftyWins,
    required this.fiftyFiftyLosses,
    required this.winRatePercentage,
    required this.distributionBuckets,
    required this.bannerStatistics,
  });

  factory StatisticsData.empty() => const StatisticsData(
    totalWishes: 0,
    totalFiveStars: 0,
    totalFourStars: 0,
    averageFiveStarPity: 0.0,
    medianPity: 0,
    earliestFiveStar: 0,
    latestFiveStar: 0,
    fiftyFiftyWins: 0,
    fiftyFiftyLosses: 0,
    winRatePercentage: 0.0,
    distributionBuckets: [
      PityDistributionBucket(label: '1–20', count: 0, percentage: 0),
      PityDistributionBucket(label: '21–40', count: 0, percentage: 0),
      PityDistributionBucket(label: '41–60', count: 0, percentage: 0),
      PityDistributionBucket(label: '61–70', count: 0, percentage: 0),
      PityDistributionBucket(label: '71–75', count: 0, percentage: 0),
      PityDistributionBucket(label: '76–80', count: 0, percentage: 0),
      PityDistributionBucket(label: '81–90', count: 0, percentage: 0),
    ],
    bannerStatistics: [],
  );
}

class StatisticsCalculator {
  const StatisticsCalculator();

  StatisticsData computeStatistics(List<Wish> wishes) {
    if (wishes.isEmpty) {
      return StatisticsData.empty();
    }

    final totalWishes = wishes.length;
    final fiveStars = wishes.where((w) => w.rarity == 5).toList();
    final fourStars = wishes.where((w) => w.rarity == 4).toList();
    final totalFiveStars = fiveStars.length;
    final totalFourStars = fourStars.length;

    // Average 5★ pity
    double avgPity = 0.0;
    if (totalFiveStars > 0) {
      final totalPitySum = fiveStars.fold<int>(0, (sum, w) => sum + w.pity);
      avgPity = double.parse(
        (totalPitySum / totalFiveStars).toStringAsFixed(1),
      );
    }

    // Median pity
    int median = 0;
    if (totalFiveStars > 0) {
      final pities = fiveStars.map((w) => w.pity).toList()..sort();
      if (pities.length % 2 == 1) {
        median = pities[pities.length ~/ 2];
      } else {
        median =
            ((pities[(pities.length ~/ 2) - 1] + pities[pities.length ~/ 2]) /
                    2)
                .round();
      }
    }

    // Earliest and Latest 5★
    int earliest = 0;
    int latest = 0;
    if (totalFiveStars > 0) {
      earliest = fiveStars.map((w) => w.pity).reduce((a, b) => a < b ? a : b);
      latest = fiveStars.map((w) => w.pity).reduce((a, b) => a > b ? a : b);
    }

    // 50/50 wins and losses (Character Event banner)
    // Only nonGuaranteedFeatured counts as a 50/50 win, and offBannerLoss counts as a loss.
    // Guaranteed pulls and unknown pulls are strictly excluded from the 50/50 win-rate denominator.
    int wins = 0;
    int losses = 0;
    for (final w in fiveStars) {
      if (w.bannerType == BannerType.characterEvent ||
          w.gachaType == '301' ||
          w.gachaType == '400') {
        if (w.acquisitionContext == AcquisitionContext.nonGuaranteedFeatured) {
          wins++;
        } else if (w.acquisitionContext == AcquisitionContext.offBannerLoss) {
          losses++;
        }
        // Note: AcquisitionContext.guaranteed, unknown, and notApplicable are excluded
      }
    }
    final totalFiftyFifty = wins + losses;
    final winRate = totalFiftyFifty > 0
        ? double.parse(((wins / totalFiftyFifty) * 100.0).toStringAsFixed(1))
        : 0.0;

    // Distribution Buckets (1-20, 21-40, 41-60, 61-70, 71-75, 76-80, 81-90)
    int b1 = 0, b2 = 0, b3 = 0, b4 = 0, b5 = 0, b6 = 0, b7 = 0;
    for (final w in fiveStars) {
      final p = w.pity;
      if (p <= 20) {
        b1++;
      } else if (p <= 40) {
        b2++;
      } else if (p <= 60) {
        b3++;
      } else if (p <= 70) {
        b4++;
      } else if (p <= 75) {
        b5++;
      } else if (p <= 80) {
        b6++;
      } else {
        b7++;
      }
    }

    double pct(int count) => totalFiveStars > 0
        ? double.parse(((count / totalFiveStars) * 100.0).toStringAsFixed(1))
        : 0.0;

    final buckets = [
      PityDistributionBucket(label: '1–20', count: b1, percentage: pct(b1)),
      PityDistributionBucket(label: '21–40', count: b2, percentage: pct(b2)),
      PityDistributionBucket(label: '41–60', count: b3, percentage: pct(b3)),
      PityDistributionBucket(label: '61–70', count: b4, percentage: pct(b4)),
      PityDistributionBucket(label: '71–75', count: b5, percentage: pct(b5)),
      PityDistributionBucket(label: '76–80', count: b6, percentage: pct(b6)),
      PityDistributionBucket(label: '81–90', count: b7, percentage: pct(b7)),
    ];

    // Banner Breakdown
    final List<BannerStatistic> bannerStats = [];
    for (final bType in [
      BannerType.characterEvent,
      BannerType.weaponEvent,
      BannerType.standard,
    ]) {
      final bWishes = wishes.where((w) => w.bannerType == bType).toList();
      final bFiveStars = bWishes.where((w) => w.rarity == 5).toList();
      final bFourStars = bWishes.where((w) => w.rarity == 4).toList();
      double bAvgPity = 0.0;
      if (bFiveStars.isNotEmpty) {
        bAvgPity = double.parse(
          (bFiveStars.fold<int>(0, (sum, w) => sum + w.pity) /
                  bFiveStars.length)
              .toStringAsFixed(1),
        );
      }
      bannerStats.add(
        BannerStatistic(
          bannerType: bType,
          totalWishes: bWishes.length,
          fiveStarCount: bFiveStars.length,
          fourStarCount: bFourStars.length,
          averagePity: bAvgPity,
        ),
      );
    }

    return StatisticsData(
      totalWishes: totalWishes,
      totalFiveStars: totalFiveStars,
      totalFourStars: totalFourStars,
      averageFiveStarPity: avgPity,
      medianPity: median,
      earliestFiveStar: earliest,
      latestFiveStar: latest,
      fiftyFiftyWins: wins,
      fiftyFiftyLosses: losses,
      winRatePercentage: winRate,
      distributionBuckets: buckets,
      bannerStatistics: bannerStats,
    );
  }
}
