import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/account.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../providers/account_provider.dart';

class AccountSwitcherDialog extends ConsumerWidget {
  final VoidCallback? onAddAccount;

  const AccountSwitcherDialog({super.key, this.onAddAccount});

  static Future<void> show(BuildContext context, {VoidCallback? onAddAccount}) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: l10n.switchGenshinAccount,
      subtitle: l10n.manageLocalProfiles,
      content: AccountSwitcherDialog(onAddAccount: onAddAccount),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Account account) {
    final l10n = AppLocalizations.of(context);
    AppDialog.show(
      context: context,
      title: l10n.deleteAccountQuestion,
      subtitle: l10n.deleteAccountSubtitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.deleteAccountWarning(account.label, account.uid),
            style: AppTypography.bodyMedium.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: l10n.cancel,
                variant: AppButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              AppButton(
                label: l10n.deleteAccount,
                variant: AppButtonVariant.danger,
                onPressed: () async {
                  Navigator.of(context).pop();
                  await ref
                      .read(accountListProvider.notifier)
                      .deleteAccount(account.internalId);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(accountListProvider);
    final activeAccount = ref.watch(activeAccountProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final account in accounts) ...[
          _AccountTile(
            account: account,
            isActive: account.internalId == activeAccount?.internalId,
            onSelect: () {
              ref
                  .read(activeAccountProvider.notifier)
                  .selectAccount(account.internalId);
              Navigator.of(context).pop();
            },
            onDelete: () => _confirmDelete(context, ref, account),
          ),
          const SizedBox(height: AppSpacing.spacing8),
        ],
        const SizedBox(height: AppSpacing.spacing12),
        AppButton(
          key: const Key('add-account-from-genshin'),
          label: l10n.addNewAccountProfile,
          icon: const Icon(Icons.person_add_alt_1_outlined),
          variant: AppButtonVariant.secondary,
          isFullWidth: true,
          onPressed: onAddAccount == null
              ? null
              : () {
                  Navigator.of(context).pop();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    onAddAccount?.call();
                  });
                },
        ),
      ],
    );
  }
}

class _AccountTile extends StatefulWidget {
  final Account account;
  final bool isActive;
  final VoidCallback onSelect;
  final VoidCallback? onDelete;

  const _AccountTile({
    required this.account,
    required this.isActive,
    required this.onSelect,
    this.onDelete,
  });

  @override
  State<_AccountTile> createState() => _AccountTileState();
}

class _AccountTileState extends State<_AccountTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localizedServer = switch (widget.account.server) {
      'America' => l10n.serverAmerica,
      'Europe' => l10n.serverEurope,
      'Asia' => l10n.serverAsia,
      'TW/HK/MO' => l10n.serverTwHkMo,
      'China (Official)' => l10n.serverChinaOfficial,
      'China (Channel)' => l10n.serverChinaChannel,
      final server => server,
    };
    final background = widget.isActive
        ? context.appColors.goldAccent.withOpacity(0.12)
        : (_isHovered
              ? context.appColors.surfaceCardHover
              : context.appColors.surfaceCard);
    final border = Border.all(
      color: widget.isActive
          ? context.appColors.goldAccent
          : (_isHovered
                ? context.appColors.borderHighlight
                : context.appColors.borderCard),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onSelect,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing16,
            vertical: AppSpacing.spacing12,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadius.border8,
            border: border,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.isActive
                      ? context.appColors.goldAccent
                      : context.appColors.surfaceActive,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  widget.account.label.isNotEmpty
                      ? widget.account.label[0].toUpperCase()
                      : 'U',
                  style: AppTypography.titleSmall.copyWith(
                    color: widget.isActive
                        ? context.appColors.textInverse
                        : context.appColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.account.displayName,
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      l10n.accountUidAndServer(
                        widget.account.uid,
                        localizedServer,
                      ),
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onDelete != null)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: context.appColors.textMuted,
                  ),
                  tooltip: l10n.deleteProfile,
                  splashRadius: 18,
                  hoverColor: context.appColors.danger.withOpacity(0.12),
                  onPressed: widget.onDelete,
                ),
              if (widget.isActive) ...[
                const SizedBox(width: AppSpacing.spacing4),
                Icon(
                  Icons.check_circle,
                  color: context.appColors.goldAccent,
                  size: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
