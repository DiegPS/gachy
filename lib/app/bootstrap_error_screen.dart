import 'dart:io';

import 'package:flutter/material.dart';

import '../core/paths/app_paths.dart';
import '../l10n/generated/app_localizations.dart';
import '../ui/tokens/app_tokens.dart';
import '../ui/components/app_button.dart';
import '../ui/theme/app_theme.dart';

class BootstrapErrorApp extends StatelessWidget {
  final Object error;
  final StackTrace? stackTrace;
  final VoidCallback onRetry;

  const BootstrapErrorApp({
    super.key,
    required this.error,
    this.stackTrace,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.darkTheme,
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            backgroundColor: context.appColors.background,
            body: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 580),
                padding: const EdgeInsets.all(AppSpacing.spacing32),
                decoration: BoxDecoration(
                  color: context.appColors.surfaceCard,
                  borderRadius: AppRadius.border12,
                  border: Border.all(
                    color: context.appColors.danger.withOpacity(0.4),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.spacing10),
                          decoration: BoxDecoration(
                            color: context.appColors.danger.withOpacity(0.15),
                            borderRadius: AppRadius.border8,
                          ),
                          child: Icon(
                            Icons.error_outline,
                            color: context.appColors.danger,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.spacing16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.databaseInitializationFailed,
                                style: AppTypography.titleMedium.copyWith(
                                  color: context.appColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.spacing4),
                              Text(
                                l10n.databaseOpenFailed,
                                style: AppTypography.bodySmall.copyWith(
                                  color: context.appColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.spacing20),
                    Text(
                      l10n.databaseDataSafeExplanation,
                      style: AppTypography.bodyMedium.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.spacing12),
                      decoration: BoxDecoration(
                        color: context.appColors.surface,
                        borderRadius: AppRadius.border6,
                        border: Border.all(
                          color: context.appColors.borderSubtle,
                        ),
                      ),
                      child: SelectableText(
                        error.toString(),
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.danger,
                          fontFamily: 'Consolas',
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing24),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.spacing12,
                      runSpacing: AppSpacing.spacing8,
                      children: [
                        AppButton(
                          label: l10n.openDataFolder,
                          icon: const Icon(Icons.folder_open_outlined),
                          variant: AppButtonVariant.secondary,
                          onPressed: () async {
                            try {
                              final dir = await AppPaths.baseDirectory;
                              if (Platform.isWindows) {
                                await Process.run('explorer.exe', [dir.path]);
                              }
                            } catch (_) {}
                          },
                        ),
                        AppButton(
                          label: l10n.retryDatabase,
                          icon: const Icon(Icons.refresh),
                          variant: AppButtonVariant.primary,
                          onPressed: onRetry,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
