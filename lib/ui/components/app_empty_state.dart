import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';
import 'app_button.dart';

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? secondaryAction;

  const AppEmptyState({
    super.key,
    this.icon = Icons.auto_awesome,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(AppSpacing.spacing32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: context.appColors.surfaceCard,
                shape: BoxShape.circle,
                border: Border.all(color: context.appColors.borderCard),
              ),
              child: Icon(icon, size: 28, color: context.appColors.goldAccent),
            ),
            const SizedBox(height: AppSpacing.spacing20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.titleMedium.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textSecondary,
                height: 1.5,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.spacing24),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: AppButtonVariant.primary,
                size: AppButtonSize.regular,
              ),
            ],
            if (secondaryAction != null) ...[
              const SizedBox(height: AppSpacing.spacing12),
              secondaryAction!,
            ],
          ],
        ),
      ),
    );
  }
}
