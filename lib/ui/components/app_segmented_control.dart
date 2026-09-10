import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class SegmentItem<T> {
  final T value;
  final String label;
  final Widget? icon;

  const SegmentItem({required this.value, required this.label, this.icon});
}

class AppSegmentedControl<T> extends StatelessWidget {
  final T selectedValue;
  final List<SegmentItem<T>> items;
  final ValueChanged<T> onValueChanged;
  final double height;

  const AppSegmentedControl({
    super.key,
    required this.selectedValue,
    required this.items,
    required this.onValueChanged,
    this.height = ColorPalette.heightRegular,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadius.border8,
        border: Border.all(color: context.appColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((item) {
          final isSelected = item.value == selectedValue;
          return _SegmentButton<T>(
            item: item,
            isSelected: isSelected,
            onTap: () => onValueChanged(item.value),
          );
        }).toList(),
      ),
    );
  }
}

class _SegmentButton<T> extends StatefulWidget {
  final SegmentItem<T> item;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SegmentButton<T>> createState() => _SegmentButtonState<T>();
}

class _SegmentButtonState<T> extends State<_SegmentButton<T>> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.transparent;
    if (widget.isSelected) {
      bg = context.appColors.surfaceCardHover;
    } else if (_isHovered) {
      bg = context.appColors.surfaceCard.withOpacity(0.5);
    }

    final textColor = widget.isSelected
        ? context.appColors.goldAccentLight
        : (_isHovered
              ? context.appColors.textPrimary
              : context.appColors.textSecondary);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.border6,
            border: Border.all(
              color: widget.isSelected
                  ? context.appColors.goldAccent.withOpacity(0.4)
                  : Colors.transparent,
              width: 1,
            ),
            boxShadow: widget.isSelected ? AppShadows.subtle : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.item.icon != null) ...[
                IconTheme(
                  data: IconThemeData(color: textColor, size: 14),
                  child: widget.item.icon!,
                ),
                const SizedBox(width: AppSpacing.spacing6),
              ],
              Text(
                widget.item.label,
                style: AppTypography.labelMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
