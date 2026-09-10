import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

enum AppProgressVariant { gold, purple, green, blue }

class AppProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final double height;
  final AppProgressVariant variant;
  final double? softPityMarker; // e.g. 74/90 = 0.822
  final String? label;
  final String? valueText;

  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 8.0,
    this.variant = AppProgressVariant.gold,
    this.softPityMarker,
    this.label,
    this.valueText,
  });

  LinearGradient _getGradient() {
    switch (variant) {
      case AppProgressVariant.gold:
        return const LinearGradient(
          colors: [Color(0xFFE8A838), Color(0xFFFFD166)],
        );
      case AppProgressVariant.purple:
        return const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFFC084FC)],
        );
      case AppProgressVariant.green:
        return const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF34D399)],
        );
      case AppProgressVariant.blue:
        return const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final clampedValue = value.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null || valueText != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: AppTypography.labelMedium.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              if (valueText != null)
                Text(
                  valueText!,
                  style: AppTypography.labelMedium.copyWith(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing6),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final trackWidth = constraints.maxWidth;
            final fillWidth = trackWidth * clampedValue;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Background track
                Container(
                  height: height,
                  width: trackWidth,
                  decoration: BoxDecoration(
                    color: context.appColors.surfaceCard,
                    borderRadius: BorderRadius.circular(height / 2),
                    border: Border.all(
                      color: context.appColors.borderSubtle,
                      width: 0.5,
                    ),
                  ),
                ),

                // Active Fill
                AnimatedContainer(
                  duration: AppDurations.normal,
                  curve: AppDurations.defaultCurve,
                  height: height,
                  width: fillWidth,
                  decoration: BoxDecoration(
                    gradient: _getGradient(),
                    borderRadius: BorderRadius.circular(height / 2),
                    boxShadow: [
                      BoxShadow(
                        color: _getGradient().colors.first.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),

                // Soft Pity Marker
                if (softPityMarker != null &&
                    softPityMarker! > 0 &&
                    softPityMarker! < 1.0)
                  Positioned(
                    left: (trackWidth * softPityMarker!) - 1,
                    top: -2,
                    bottom: -2,
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: context.appColors.textPrimary.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
