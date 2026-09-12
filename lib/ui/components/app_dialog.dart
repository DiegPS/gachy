import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../tokens/app_tokens.dart';
import 'app_icon_button.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget content;
  final List<Widget>? actions;
  final double maxWidth;
  final bool showCloseButton;

  const AppDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.actions,
    this.maxWidth = 520.0,
    this.showCloseButton = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    required Widget content,
    List<Widget>? actions,
    double maxWidth = 520.0,
    bool barrierDismissible = true,
    bool showCloseButton = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: const Color(0x99000000),
      builder: (ctx) => PopScope(
        canPop: barrierDismissible,
        child: AppDialog(
          title: title,
          subtitle: subtitle,
          content: content,
          actions: actions,
          maxWidth: maxWidth,
          showCloseButton: showCloseButton,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: maxWidth,
          margin: const EdgeInsets.all(AppSpacing.spacing24),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: AppRadius.border16,
            border: Border.all(color: context.appColors.borderCard),
            boxShadow: AppShadows.dialog,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing20,
                  vertical: AppSpacing.spacing16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTypography.titleMedium.copyWith(
                              color: context.appColors.textPrimary,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpacing.spacing4),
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
                    if (showCloseButton)
                      AppIconButton(
                        icon: const Icon(Icons.close),
                        size: 28,
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: AppLocalizations.of(context).closeWithEscape,
                      ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: context.appColors.borderSubtle,
              ),

              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.spacing20),
                  child: Material(
                    type: MaterialType.transparency,
                    child: content,
                  ),
                ),
              ),

              // Actions
              if (actions != null && actions!.isNotEmpty) ...[
                Divider(
                  height: 1,
                  thickness: 1,
                  color: context.appColors.borderSubtle,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing20,
                    vertical: AppSpacing.spacing12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      for (int i = 0; i < actions!.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.spacing8),
                        actions![i],
                      ],
                    ],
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
