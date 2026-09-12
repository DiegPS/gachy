import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../ui/components/app_badge.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../../domain/games/game_id.dart';
import '../../../domain/games/hoyo_game_profile.dart';

enum ImportSource { genshinClient, uigfFile, fullArchive }

class ImportSourceDialog extends StatelessWidget {
  const ImportSourceDialog({super.key, this.gameId = GameId.genshinImpact});

  final GameId gameId;

  static Future<ImportSource?> show(
    BuildContext context, {
    GameId gameId = GameId.genshinImpact,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show<ImportSource>(
      context: context,
      title: l10n.importData,
      subtitle: l10n.chooseImportSource,
      maxWidth: 620,
      content: ImportSourceDialog(gameId: gameId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final game = HoyoGameProfile.forGame(gameId);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ImportSourceTile(
          icon: Icons.auto_awesome,
          title: gameId == GameId.genshinImpact
              ? l10n.syncFromGenshin
              : l10n.syncFromGame(game.displayName),
          description: gameId == GameId.genshinImpact
              ? l10n.syncFromGenshinDescription
              : l10n.syncFromGameDescription(game.historyName),
          badge: l10n.recommended,
          isPrimary: true,
          onTap: () => Navigator.of(context).pop(ImportSource.genshinClient),
        ),
        const SizedBox(height: AppSpacing.spacing10),
        _ImportSourceTile(
          icon: Icons.file_download_outlined,
          title: l10n.importUigfFile,
          description: l10n.importUigfDescription,
          onTap: () => Navigator.of(context).pop(ImportSource.uigfFile),
        ),
        const SizedBox(height: AppSpacing.spacing16),
        Divider(height: 1, color: context.appColors.borderSubtle),
        const SizedBox(height: AppSpacing.spacing16),
        _ImportSourceTile(
          icon: Icons.settings_backup_restore_outlined,
          title: l10n.restoreFullArchive,
          description: l10n.restoreFullArchiveDescription,
          isDestructive: true,
          onTap: () => Navigator.of(context).pop(ImportSource.fullArchive),
        ),
      ],
    );
  }
}

class _ImportSourceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? badge;
  final bool isPrimary;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ImportSourceTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.badge,
    this.isPrimary = false,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isDestructive
        ? context.appColors.warning
        : isPrimary
        ? context.appColors.goldAccent
        : context.appColors.info;

    return Semantics(
      button: true,
      label: title,
      hint: description,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.border12,
          focusColor: accent.withOpacity(0.10),
          hoverColor: accent.withOpacity(0.06),
          child: Ink(
            padding: const EdgeInsets.all(AppSpacing.spacing16),
            decoration: BoxDecoration(
              color: context.appColors.surfaceCard,
              borderRadius: AppRadius.border12,
              border: Border.all(
                color: isPrimary
                    ? context.appColors.borderHighlight
                    : context.appColors.borderCard,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.10),
                    borderRadius: AppRadius.border12,
                    border: Border.all(color: accent.withOpacity(0.24)),
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const SizedBox(width: AppSpacing.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: AppTypography.titleSmall.copyWith(
                                color: context.appColors.textPrimary,
                              ),
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: AppSpacing.spacing8),
                            AppBadge(
                              label: badge!,
                              variant: AppBadgeVariant.gold,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.spacing4),
                      Text(
                        description,
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing12),
                Icon(
                  Icons.chevron_right,
                  color: context.appColors.textMuted,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
