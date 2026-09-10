import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppChip extends StatefulWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool>? onSelected;
  final Widget? leading;
  final String? count;

  const AppChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onSelected,
    this.leading,
    this.count,
  });

  @override
  State<AppChip> createState() => _AppChipState();
}

class _AppChipState extends State<AppChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isSelected
        ? context.appColors.goldAccent.withOpacity(0.18)
        : (_isHovered
              ? context.appColors.surfaceCardHover
              : context.appColors.surfaceCard);

    final border = Border.all(
      color: widget.isSelected
          ? context.appColors.goldAccent
          : (_isHovered
                ? context.appColors.borderHighlight
                : Colors.transparent),
      width: 1,
    );

    final textColor = widget.isSelected
        ? context.appColors.goldAccentLight
        : (_isHovered
              ? context.appColors.textPrimary
              : context.appColors.textSecondary);

    return MouseRegion(
      cursor: widget.onSelected != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onSelected != null
            ? () => widget.onSelected!(!widget.isSelected)
            : null,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing12,
            vertical: AppSpacing.spacing4,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.borderFull,
            border: border,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.leading != null) ...[
                widget.leading!,
                const SizedBox(width: AppSpacing.spacing6),
              ],
              Text(
                widget.label,
                style: AppTypography.labelMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.count != null) ...[
                const SizedBox(width: AppSpacing.spacing6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? context.appColors.goldAccent.withOpacity(0.3)
                        : context.appColors.surfaceActive,
                    borderRadius: AppRadius.borderFull,
                  ),
                  child: Text(
                    widget.count!,
                    style: AppTypography.labelSmall.copyWith(
                      color: textColor,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
