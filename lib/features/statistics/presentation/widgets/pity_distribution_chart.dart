import 'package:flutter/material.dart';

import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../providers/statistics_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

class PityDistributionChart extends StatelessWidget {
  final List<PityDistributionBucket> buckets;

  const PityDistributionChart({super.key, required this.buckets});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Find highest count to normalize bar heights
    final maxCount = buckets.fold<int>(
      1,
      (max, b) => b.count > max ? b.count : max,
    );
    final totalPulls = buckets.fold<int>(0, (sum, b) => sum + b.count);
    final peakBucket = totalPulls > 0
        ? buckets.reduce((a, b) => a.count >= b.count ? a : b)
        : null;
    final peakZoneText = (peakBucket != null && peakBucket.count > 0)
        ? l10n.peakPityZone(
            peakBucket.label,
            peakBucket.percentage.toStringAsFixed(1),
          )
        : l10n.noFiveStarPullsRecorded;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.bar_chart,
                size: 18,
                color: context.appColors.goldAccent,
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.fiveStarPityDistribution,
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      peakZoneText,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.goldAccentLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing24),

          // Bar chart
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final bucket in buckets)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.spacing6,
                      ),
                      child: _DistributionBar(
                        bucket: bucket,
                        heightFraction: bucket.count / maxCount,
                        isPeak: bucket.count == maxCount,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DistributionBar extends StatefulWidget {
  final PityDistributionBucket bucket;
  final double heightFraction;
  final bool isPeak;

  const _DistributionBar({
    required this.bucket,
    required this.heightFraction,
    required this.isPeak,
  });

  @override
  State<_DistributionBar> createState() => _DistributionBarState();
}

class _DistributionBarState extends State<_DistributionBar> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final barHeight = (widget.heightFraction * 130).clamp(12.0, 130.0);

    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Tooltip(
        message: l10n.distributionTooltip(
          widget.bucket.label,
          widget.bucket.count,
          widget.bucket.percentage.toString(),
        ),
        excludeFromSemantics: true,
        waitDuration: const Duration(milliseconds: 150),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Count text on top
            Text(
              '${widget.bucket.count}',
              style: AppTypography.labelSmall.copyWith(
                color: widget.isPeak || _isHovered
                    ? context.appColors.goldAccentLight
                    : context.appColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),

            // Bar shape
            AnimatedContainer(
              duration: AppDurations.fast,
              height: barHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: widget.isPeak
                      ? [
                          context.appColors.goldAccent,
                          context.appColors.goldAccentLight.withOpacity(0.6),
                        ]
                      : (_isHovered
                            ? [
                                context.appColors.surfaceActive,
                                context.appColors.surfaceCardHover,
                              ]
                            : [
                                context.appColors.surfaceCardHover,
                                context.appColors.surfaceCard,
                              ]),
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.r6),
                  topRight: Radius.circular(AppRadius.r6),
                ),
                border: Border.all(
                  color: widget.isPeak
                      ? context.appColors.goldAccent
                      : context.appColors.borderCard,
                  width: 1,
                ),
                boxShadow: widget.isPeak ? AppShadows.goldGlow : null,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing8),

            // Range label
            Text(
              widget.bucket.label,
              style: AppTypography.labelSmall.copyWith(
                color: widget.isPeak
                    ? context.appColors.goldAccent
                    : context.appColors.textMuted,
                fontWeight: widget.isPeak ? FontWeight.w700 : FontWeight.normal,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
