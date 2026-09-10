import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/database_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/tokens/app_tokens.dart';

class DatabaseStatusCard extends ConsumerWidget {
  const DatabaseStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final healthAsync = ref.watch(databaseHealthProvider);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: context.appColors.surfaceCard,
        borderRadius: AppRadius.border12,
        border: Border.all(color: context.appColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.spacing8),
                decoration: BoxDecoration(
                  color: context.appColors.goldAccentGlow,
                  borderRadius: AppRadius.border8,
                ),
                child: Icon(
                  Icons.storage_outlined,
                  color: context.appColors.goldAccent,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.sqliteDatabaseEngine,
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.sqliteTruthSource,
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              healthAsync.when(
                data: (info) => _HealthBadge(
                  label: l10n.databaseHealthy(info.schemaVersion),
                  color: context.appColors.success,
                ),
                loading: () => _HealthBadge(
                  label: l10n.databaseChecking,
                  color: context.appColors.textMuted,
                ),
                error: (_, _) => _HealthBadge(
                  label: l10n.databaseUnavailable,
                  color: context.appColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),
          healthAsync.when(
            data: (info) => Wrap(
              spacing: AppSpacing.spacing24,
              runSpacing: AppSpacing.spacing12,
              children: [
                _StatusMetric(
                  label: l10n.databaseMetric,
                  value: 'wish_tracker.db',
                ),
                _StatusMetric(
                  label: l10n.accountsMetric,
                  value: '${info.accountsCount}',
                ),
                _StatusMetric(
                  label: l10n.totalWishesMetric,
                  value: '${info.wishesCount}',
                ),
                _StatusMetric(
                  label: l10n.schemaMetric,
                  value: l10n.schemaVersion(info.schemaVersion),
                ),
              ],
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => Text(
              l10n.databaseHealthReadFailed,
              style: AppTypography.labelSmall.copyWith(
                color: context.appColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _HealthBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing10,
        vertical: AppSpacing.spacing4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: AppRadius.border16,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.spacing6),
          Text(
            label.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusMetric extends StatelessWidget {
  final String label;
  final String value;

  const _StatusMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: context.appColors.textMuted,
            fontSize: 10,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing4),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
