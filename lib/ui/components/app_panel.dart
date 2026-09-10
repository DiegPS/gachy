import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppPanel extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry contentPadding;

  const AppPanel({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.contentPadding = const EdgeInsets.all(AppSpacing.spacing16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadius.border12,
        border: Border.all(color: context.appColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null || trailing != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing16,
                vertical: AppSpacing.spacing12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          Text(
                            title!,
                            style: AppTypography.titleSmall.copyWith(
                              color: context.appColors.textPrimary,
                            ),
                          ),
                        if (subtitle != null) ...[
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            subtitle!,
                            style: AppTypography.bodySmall.copyWith(
                              color: context.appColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: context.appColors.borderSubtle,
            ),
          ],
          Padding(padding: contentPadding, child: child),
        ],
      ),
    );
  }
}
