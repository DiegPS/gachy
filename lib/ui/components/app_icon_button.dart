import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppIconButton extends StatefulWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color? color;
  final Color? hoverColor;
  final Color? backgroundColor;
  final bool hasBorder;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 32.0,
    this.color,
    this.hoverColor,
    this.backgroundColor,
    this.hasBorder = false,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bg =
        widget.backgroundColor ??
        (_isHovered
            ? (widget.hoverColor ?? context.appColors.surfaceCardHover)
            : Colors.transparent);

    final iconColor = widget.onPressed == null
        ? context.appColors.textMuted
        : (_isHovered
              ? (widget.color ?? context.appColors.goldAccent)
              : (widget.color ?? context.appColors.textSecondary));

    final child = MouseRegion(
      cursor: widget.onPressed != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.border6,
            border: widget.hasBorder
                ? Border.all(
                    color: _isHovered
                        ? context.appColors.borderHighlight
                        : context.appColors.borderSubtle,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: IconTheme(
            data: IconThemeData(color: iconColor, size: widget.size * 0.55),
            child: widget.icon,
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
