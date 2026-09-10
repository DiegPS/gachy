import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';
import 'app_card.dart';

class AppMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtext;
  final Widget? badge;
  final Widget? icon;
  final Color? valueColor;

  const AppMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.subtext,
    this.badge,
    this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              if (badge != null)
                badge!
              else if (icon != null)
                IconTheme(
                  data: IconThemeData(
                    color: context.appColors.textMuted,
                    size: 16,
                  ),
                  child: icon!,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing8),
          Text(
            value,
            style: AppTypography.numberMetric.copyWith(
              color: valueColor ?? context.appColors.textPrimary,
            ),
          ),
          if (subtext != null) ...[
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              subtext!,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
