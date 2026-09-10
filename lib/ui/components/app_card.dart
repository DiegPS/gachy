import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool isInteractive;
  final bool hasGlow;
  final Color? borderColor;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.spacing16),
    this.onTap,
    this.isInteractive = false,
    this.hasGlow = false,
    this.borderColor,
    this.backgroundColor,
    this.borderRadius,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = widget.borderRadius ?? AppRadius.border12;
    final isClickable = widget.onTap != null || widget.isInteractive;

    final border = Border.all(
      color:
          widget.borderColor ??
          (_isHovered && isClickable
              ? context.appColors.borderHighlight
              : context.appColors.borderCard),
      width: 1.0,
    );

    final bg =
        widget.backgroundColor ??
        (_isHovered && isClickable
            ? context.appColors.surfaceCardHover
            : context.appColors.surfaceCard);

    Widget content = AnimatedContainer(
      duration: AppDurations.fast,
      curve: AppDurations.defaultCurve,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: effectiveRadius,
        border: border,
        boxShadow: widget.hasGlow || (_isHovered && isClickable)
            ? AppShadows.card
            : AppShadows.subtle,
      ),
      child: widget.child,
    );

    if (isClickable) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(onTap: widget.onTap, child: content),
      );
    }

    return content;
  }
}
