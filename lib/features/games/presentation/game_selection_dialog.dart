import 'package:flutter/material.dart';

import '../../../domain/games/game_id.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/tokens/app_tokens.dart';

class GameSelectionDialog extends StatelessWidget {
  const GameSelectionDialog({super.key});

  static Future<GameId?> show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show<GameId>(
      context: context,
      title: l10n.chooseGame,
      subtitle: l10n.chooseGameSubtitle,
      maxWidth: 560,
      content: const GameSelectionDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const profiles = HoyoGameProfile.supported;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final profile in profiles) ...[
          Semantics(
            button: true,
            label: profile.displayName,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: Key('select-game-${profile.gameId.storageKey}'),
                borderRadius: AppRadius.border12,
                onTap: () => Navigator.of(context).pop(profile.gameId),
                child: Ink(
                  padding: const EdgeInsets.all(AppSpacing.spacing16),
                  decoration: BoxDecoration(
                    color: context.appColors.surfaceCard,
                    borderRadius: AppRadius.border12,
                    border: Border.all(color: context.appColors.borderCard),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _icon(profile.gameId),
                        color: context.appColors.goldAccent,
                      ),
                      const SizedBox(width: AppSpacing.spacing12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              style: AppTypography.titleSmall.copyWith(
                                color: context.appColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.spacing2),
                            Text(
                              profile.historyName,
                              style: AppTypography.bodySmall.copyWith(
                                color: context.appColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: context.appColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (profile != profiles.last)
            const SizedBox(height: AppSpacing.spacing8),
        ],
      ],
    );
  }

  IconData _icon(GameId gameId) => switch (gameId) {
    GameId.genshinImpact => Icons.auto_awesome,
    GameId.honkaiStarRail => Icons.train_outlined,
    GameId.zenlessZoneZero => Icons.bolt_outlined,
  };
}
