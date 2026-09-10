import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppNavigationItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isCollapsed;
  final String? badgeText;

  const AppNavigationItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isCollapsed = false,
    this.badgeText,
  });

  @override
  State<AppNavigationItem> createState() => _AppNavigationItemState();
}

class _AppNavigationItemState extends State<AppNavigationItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.transparent;
    Color iconAndTextColor;

    if (widget.isSelected) {
      bg = context.appColors.surfaceCardHover;
      iconAndTextColor = context.appColors.goldAccent;
    } else if (_isHovered) {
      bg = context.appColors.surfaceCard.withOpacity(0.5);
      iconAndTextColor = context.appColors.textPrimary;
    } else {
      iconAndTextColor = context.appColors.textSecondary;
    }

    Widget content = AnimatedContainer(
      duration: AppDurations.fast,
      height: 40,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing8,
        vertical: AppSpacing.spacing2,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: widget.isCollapsed
            ? AppSpacing.spacing8
            : AppSpacing.spacing12,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.border8,
        border: widget.isSelected
            ? Border.all(
                color: context.appColors.goldAccent.withOpacity(0.3),
                width: 1,
              )
            : null,
      ),
      child: Row(
        mainAxisAlignment: widget.isCollapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Icon(widget.icon, size: 18, color: iconAndTextColor),
          if (!widget.isCollapsed) ...[
            const SizedBox(width: AppSpacing.spacing12),
            Expanded(
              child: Text(
                widget.label,
                style: AppTypography.labelLarge.copyWith(
                  color: iconAndTextColor,
                  fontWeight: widget.isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.badgeText != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: context.appColors.goldAccentGlow,
                  borderRadius: AppRadius.borderFull,
                ),
                child: Text(
                  widget.badgeText!,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.goldAccent,
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ],
      ),
    );

    if (widget.isCollapsed) {
      content = Tooltip(
        message: widget.label,
        excludeFromSemantics: true,
        waitDuration: const Duration(milliseconds: 200),
        child: content,
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(onTap: widget.onTap, child: content),
    );
  }
}
