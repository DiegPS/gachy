import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/account.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_text_field.dart';
import '../providers/account_provider.dart';

class AccountSwitcherDialog extends ConsumerStatefulWidget {
  const AccountSwitcherDialog({super.key});

  static Future<void> show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: l10n.switchGenshinAccount,
      subtitle: l10n.manageLocalProfiles,
      content: const AccountSwitcherDialog(),
    );
  }

  @override
  ConsumerState<AccountSwitcherDialog> createState() =>
      _AccountSwitcherDialogState();
}

class _AccountSwitcherDialogState extends ConsumerState<AccountSwitcherDialog> {
  bool _isCreating = false;
  final _uidController = TextEditingController();
  final _labelController = TextEditingController();
  String _selectedServer = 'America';

  @override
  void dispose() {
    _uidController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _confirmDelete(Account account) {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(accountListProvider);
    final activeAccount = ref.watch(activeAccountProvider);

    if (_isCreating) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: l10n.genshinUid,
            hintText: l10n.uidExample,
            controller: _uidController,
          ),
          const SizedBox(height: AppSpacing.spacing12),
          AppTextField(
            label: l10n.profileLabel,
            hintText: l10n.profileLabelExample,
            controller: _labelController,
          ),
          const SizedBox(height: AppSpacing.spacing12),
          Text(
            l10n.serverRegion,
            style: AppTypography.labelMedium.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing6),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing12,
            ),
            decoration: BoxDecoration(
              color: context.appColors.surfaceCard,
              borderRadius: AppRadius.border8,
              border: Border.all(color: context.appColors.borderCard),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedServer,
                dropdownColor: context.appColors.surfaceOverlay,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: 'America',
                    child: Text(l10n.serverAmerica),
                  ),
                  DropdownMenuItem(
                    value: 'Europe',
                    child: Text(l10n.serverEurope),
                  ),
                  DropdownMenuItem(value: 'Asia', child: Text(l10n.serverAsia)),
                  DropdownMenuItem(
                    value: 'TW/HK/MO',
                    child: Text(l10n.serverTwHkMo),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedServer = val);
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.spacing20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: l10n.cancel,
                variant: AppButtonVariant.ghost,
                onPressed: () => setState(() => _isCreating = false),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              AppButton(
                label: l10n.createProfile,
                variant: AppButtonVariant.primary,
                onPressed: () async {
                  if (_uidController.text.trim().isEmpty) return;
                  final newAcc = Account(
                    internalId: 'acc_${DateTime.now().millisecondsSinceEpoch}',
                    uid: _uidController.text.trim(),
                    server: _selectedServer,
                    label: _labelController.text.trim().isNotEmpty
                        ? _labelController.text.trim()
                        : 'UID ${_uidController.text.trim()}',
                    createdAt: DateTime.now(),
                    lastUsedAt: DateTime.now(),
                  );
                  await ref
                      .read(accountListProvider.notifier)
                      .addAccount(newAcc);
                  await ref
                      .read(activeAccountProvider.notifier)
                      .selectAccount(newAcc.internalId);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final acc in accounts) ...[
          _AccountTile(
            account: acc,
            isActive: acc.internalId == activeAccount?.internalId,
            onSelect: () {
              ref
                  .read(activeAccountProvider.notifier)
                  .selectAccount(acc.internalId);
              Navigator.of(context).pop();
            },
            onDelete: () => _confirmDelete(acc),
          ),
          const SizedBox(height: AppSpacing.spacing8),
        ],
        const SizedBox(height: AppSpacing.spacing12),
        AppButton(
          label: l10n.addNewAccountProfile,
          icon: const Icon(Icons.add),
          variant: AppButtonVariant.secondary,
          isFullWidth: true,
          onPressed: () => setState(() => _isCreating = true),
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
      final server => server,
    };
    final bg = widget.isActive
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
      width: 1,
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
            color: bg,
            borderRadius: AppRadius.border8,
            border: border,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.isActive
                      ? context.appColors.goldAccent
                      : context.appColors.surfaceActive,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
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
                      widget.account.label,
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
              if (widget.onDelete != null) ...[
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
                const SizedBox(width: AppSpacing.spacing4),
              ],
              if (widget.isActive)
                Icon(
                  Icons.check_circle,
                  color: context.appColors.goldAccent,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
