import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppDropdownItem<T> {
  final T value;
  final String label;
  final Widget? icon;

  const AppDropdownItem({required this.value, required this.label, this.icon});
}

class AppDropdown<T> extends StatelessWidget {
  final T value;
  final List<AppDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? label;
  final double? width;

  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.labelMedium.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing6),
        ],
        Container(
          width: width,
          height: ColorPalette.heightRegular,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing12),
          decoration: BoxDecoration(
            color: context.appColors.surfaceCard,
            borderRadius: AppRadius.border8,
            border: Border.all(color: context.appColors.borderCard),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              dropdownColor: context.appColors.surfaceOverlay,
              borderRadius: AppRadius.border8,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: context.appColors.textSecondary,
                size: 18,
              ),
              style: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textPrimary,
              ),
              items: items.map((item) {
                return DropdownMenuItem<T>(
                  value: item.value,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.icon != null) ...[
                        item.icon!,
                        const SizedBox(width: AppSpacing.spacing8),
                      ],
                      Text(item.label),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
