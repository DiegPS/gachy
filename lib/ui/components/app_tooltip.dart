import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppTooltip extends StatelessWidget {
  final String message;
  final Widget child;
  final Duration waitDuration;

  const AppTooltip({
    super.key,
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      excludeFromSemantics: true,
      waitDuration: waitDuration,
      decoration: BoxDecoration(
        color: context.appColors.surfaceOverlay,
        borderRadius: AppRadius.border6,
        border: Border.all(color: context.appColors.borderCard),
        boxShadow: AppShadows.subtle,
      ),
      textStyle: AppTypography.bodySmall.copyWith(
        color: context.appColors.textPrimary,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing8,
        vertical: AppSpacing.spacing4,
      ),
      child: child,
    );
  }
}
