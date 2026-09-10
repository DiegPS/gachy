import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

enum AppButtonVariant { primary, secondary, ghost, danger, goldOutline }

enum AppButtonSize {
  compact(AppSpacing.spacing4, AppSpacing.spacing12, 12, 28),
  regular(AppSpacing.spacing8, AppSpacing.spacing16, 13, 36),
  large(AppSpacing.spacing12, AppSpacing.spacing24, 15, 44);

  final double verticalPadding;
  final double horizontalPadding;
  final double fontSize;
  final double height;

  const AppButtonSize(
    this.verticalPadding,
    this.horizontalPadding,
    this.fontSize,
    this.height,
  );
}

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final String? tooltip;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.isLoading = false,
    this.isFullWidth = false,
    this.tooltip,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  Color _getBackgroundColor() {
    if (widget.onPressed == null || widget.isLoading) {
      return context.appColors.borderSubtle.withOpacity(0.5);
    }
    switch (widget.variant) {
      case AppButtonVariant.primary:
        if (_isPressed) return context.appColors.goldDark;
        if (_isHovered) return context.appColors.goldAccentLight;
        return context.appColors.goldAccent;
      case AppButtonVariant.secondary:
        if (_isPressed) return context.appColors.surfaceActive;
        if (_isHovered) return context.appColors.surfaceCardHover;
        return context.appColors.surfaceCard;
      case AppButtonVariant.ghost:
        if (_isPressed) return context.appColors.surfaceActive.withOpacity(0.6);
        if (_isHovered) {
          return context.appColors.surfaceCardHover.withOpacity(0.5);
        }
        return Colors.transparent;
      case AppButtonVariant.danger:
        if (_isPressed) return context.appColors.danger.withOpacity(0.8);
        if (_isHovered) return context.appColors.danger;
        return context.appColors.dangerBg;
      case AppButtonVariant.goldOutline:
        if (_isPressed) return context.appColors.goldAccentGlow;
        if (_isHovered) {
          return context.appColors.goldAccentGlow.withOpacity(0.2);
        }
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    if (widget.onPressed == null || widget.isLoading) {
      return context.appColors.textMuted;
    }
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return context.appColors.textInverse;
      case AppButtonVariant.secondary:
      case AppButtonVariant.ghost:
        return context.appColors.textPrimary;
      case AppButtonVariant.danger:
        return _isHovered ? Colors.white : context.appColors.danger;
      case AppButtonVariant.goldOutline:
        return context.appColors.goldAccent;
    }
  }

  Border? _getBorder() {
    switch (widget.variant) {
      case AppButtonVariant.secondary:
        return Border.all(
          color: _isHovered
              ? context.appColors.borderHighlight
              : context.appColors.borderCard,
          width: 1,
        );
      case AppButtonVariant.goldOutline:
        return Border.all(color: context.appColors.goldAccent, width: 1);
      case AppButtonVariant.danger:
        return Border.all(
          color: context.appColors.danger.withOpacity(0.4),
          width: 1,
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = _getTextColor();
    final child = MouseRegion(
      cursor: widget.onPressed != null && !widget.isLoading
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.isLoading ? null : widget.onPressed,
        child: Container(
          height: widget.size.height,
          padding: EdgeInsets.symmetric(
            horizontal: widget.size.horizontalPadding,
            vertical: 0,
          ),
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            borderRadius: AppRadius.border8,
            border: _getBorder(),
            boxShadow: widget.variant == AppButtonVariant.primary && _isHovered
                ? AppShadows.goldGlow
                : null,
          ),
          child: Row(
            mainAxisSize: widget.isFullWidth
                ? MainAxisSize.max
                : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.isLoading) ...[
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      effectiveTextColor,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing8),
              ] else if (widget.icon != null) ...[
                IconTheme(
                  data: IconThemeData(
                    color: effectiveTextColor,
                    size: widget.size.fontSize + 2,
                  ),
                  child: widget.icon!,
                ),
                const SizedBox(width: AppSpacing.spacing8),
              ],
              if (widget.isFullWidth)
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: widget.size.fontSize,
                      color: effectiveTextColor,
                      fontWeight: widget.variant == AppButtonVariant.primary
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                )
              else
                Text(
                  widget.label,
                  style: AppTypography.labelLarge.copyWith(
                    fontSize: widget.size.fontSize,
                    color: effectiveTextColor,
                    fontWeight: widget.variant == AppButtonVariant.primary
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        excludeFromSemantics: true,
        child: child,
      );
    }
    return child;
  }
}
