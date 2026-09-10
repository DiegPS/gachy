import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

enum AppToastType { info, success, warning, error }

class AppToast {
  AppToast._();

  static void show(
    BuildContext context, {
    required String message,
    AppToastType type = AppToastType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.hideCurrentSnackBar();

    Color iconColor;
    IconData icon;
    switch (type) {
      case AppToastType.info:
        iconColor = context.appColors.info;
        icon = Icons.info_outline;
        break;
      case AppToastType.success:
        iconColor = context.appColors.success;
        icon = Icons.check_circle_outline;
        break;
      case AppToastType.warning:
        iconColor = context.appColors.warning;
        icon = Icons.warning_amber_outlined;
        break;
      case AppToastType.error:
        iconColor = context.appColors.danger;
        icon = Icons.error_outline;
        break;
    }

    scaffoldMessenger.showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(
          right: AppSpacing.spacing24,
          bottom: AppSpacing.spacing24,
          left: 400, // keep it pinned to desktop bottom right
        ),
        content: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing16,
            vertical: AppSpacing.spacing12,
          ),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: AppRadius.border8,
            border: Border.all(color: context.appColors.borderCard),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: AppSpacing.spacing12),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: AppSpacing.spacing12),
                TextButton(
                  onPressed: () {
                    scaffoldMessenger.hideCurrentSnackBar();
                    onAction();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: context.appColors.goldAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing8,
                      vertical: AppSpacing.spacing4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    actionLabel,
                    style: AppTypography.labelLarge.copyWith(
                      color: context.appColors.goldAccentLight,
                      fontWeight: FontWeight.w700,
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
