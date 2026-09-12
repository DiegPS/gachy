import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/models/wish.dart';
import '../../../../domain/models/banner_type.dart';
import '../../../../domain/games/hoyo_game_profile.dart';
import '../../../../data/reference/server_time_helper.dart';
import '../../../../core/formatting/app_date_time_formatter.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_text_field.dart';
import '../../providers/wish_history_provider.dart';
import '../../../accounts/providers/account_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ManualWishDialog extends ConsumerStatefulWidget {
  const ManualWishDialog({super.key});

  static Future<void> show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: l10n.manualWishEntry,
      subtitle: l10n.manualWishEntrySubtitle,
      content: const ManualWishDialog(),
    );
  }

  @override
  ConsumerState<ManualWishDialog> createState() => _ManualWishDialogState();
}

class _ManualWishDialogState extends ConsumerState<ManualWishDialog> {
  final _itemNameController = TextEditingController();
  BannerType _bannerType = BannerType.characterEvent;
  int _rarity = 5;
  WishItemType _itemType = WishItemType.character;
  late DateTime _selectedDate;
  bool _confirmed = false;

  ServerRegion get _serverRegion {
    final account = ref.read(activeAccountProvider);
    return ServerRegion.resolve(
      accountServer: account?.server,
      uid: account?.uid,
      gameId: account?.gameId ?? HoyoGameProfile.genshin.gameId,
    );
  }

  @override
  void initState() {
    super.initState();
    final account = ref.read(activeAccountProvider);
    _bannerType = HoyoGameProfile.forGame(
      account?.gameId ?? HoyoGameProfile.genshin.gameId,
    ).primaryBannerType;
    _selectedDate = ServerTimeHelper.utcToServerTime(
      DateTime.now().toUtc(),
      region: _serverRegion,
    );
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    super.dispose();
  }

  String? _getValidationError() {
    final l10n = AppLocalizations.of(context);
    if (_rarity == 3 && _itemType == WishItemType.character) {
      return l10n.invalidThreeStarCharacter;
    }
    if (_bannerType.isLimitedPrimary &&
        _rarity == 5 &&
        _itemType == WishItemType.weapon) {
      return l10n.invalidWeaponOnCharacterBanner;
    }
    if (_bannerType.isEquipmentEvent &&
        _rarity == 5 &&
        _itemType == WishItemType.character) {
      return l10n.invalidCharacterOnWeaponBanner;
    }
    return null;
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020, 9, 28),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (pickedTime != null && mounted) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _save() {
    final name = _itemNameController.text.trim();
    if (name.isEmpty || _getValidationError() != null || !_confirmed) return;

    final activeAcc = ref.read(activeAccountProvider);
    if (activeAcc == null) return;
    final accountId = activeAcc.internalId;

    final wish = Wish(
      gameId: activeAcc.gameId,
      id: 'manual_${activeAcc.gameId.storageKey}_${activeAcc.internalId}_${DateTime.now().microsecondsSinceEpoch}',
      accountId: accountId,
      time: ServerTimeHelper.serverTimeToUtc(
        _selectedDate,
        region: _serverRegion,
      ),
      itemName: name,
      itemType: _itemType,
      rarity: _rarity,
      gachaType: _bannerType.gachaTypeCode,
      bannerType: _bannerType,
      // Presentation labels are localized at render time. Persisting an
      // English display label here would leak that language after switching
      // the application to Spanish.
      bannerName: null,
      source: WishSource.manual,
      pity: 1, // Will be dynamically recalculated across banner chain
      result: _rarity == 5 ? WishResult.unknown : WishResult.notApplicable,
      createdAt: DateTime.now().toUtc(),
    );

    ref.read(wishHistoryProvider.notifier).addManualWish(wish);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasActiveAccount = ref.watch(activeAccountProvider) != null;
    final activeAccount = ref.watch(activeAccountProvider);
    final profile = HoyoGameProfile.forGame(
      activeAccount?.gameId ?? HoyoGameProfile.genshin.gameId,
    );
    final validationError = hasActiveAccount
        ? _getValidationError()
        : l10n.noAccountOnboarding;
    final isValid =
        validationError == null &&
        _itemNameController.text.trim().isNotEmpty &&
        _confirmed;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.itemName,
          hintText: l10n.itemNameHint,
          controller: _itemNameController,
          autofocus: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.spacing16),

        // Date & Time Picker
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.pullTimestamp,
                    style: AppTypography.labelMedium.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    '${AppDateTimeFormatter.of(context).serverDate(
                      ServerTimeHelper.serverTimeToUtc(_selectedDate, region: _serverRegion),
                      server: ref.read(activeAccountProvider)?.server,
                      uid: ref.read(activeAccountProvider)?.uid,
                    )} · ${TimeOfDay.fromDateTime(_selectedDate).format(context)}',
                    style: AppTypography.titleSmall.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    _serverRegion.fixedUtcLabelFor(
                      HoyoGameProfile.forGame(
                        ref.read(activeAccountProvider)?.gameId ??
                            HoyoGameProfile.genshin.gameId,
                      ).displayName,
                    ),
                    style: AppTypography.labelSmall.copyWith(
                      color: context.appColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.spacing12),
            AppButton(
              label: l10n.changeDate,
              size: AppButtonSize.compact,
              variant: AppButtonVariant.secondary,
              icon: const Icon(Icons.calendar_today_outlined),
              onPressed: _pickDate,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing16),

        // Banner selection
        Text(
          l10n.bannerType,
          style: AppTypography.labelMedium.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing12),
          decoration: BoxDecoration(
            color: context.appColors.surfaceCard,
            borderRadius: AppRadius.border8,
            border: Border.all(color: context.appColors.borderCard),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<BannerType>(
              value: _bannerType,
              dropdownColor: context.appColors.surfaceOverlay,
              isExpanded: true,
              items: profile.visibleBannerTypes.map((b) {
                return DropdownMenuItem(
                  value: b,
                  child: Text(_localizedBannerName(l10n, b)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _bannerType = val);
              },
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.spacing16),

        // Rarity & Item Type Row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rarity,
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
                      child: DropdownButton<int>(
                        value: _rarity,
                        dropdownColor: context.appColors.surfaceOverlay,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(
                            value: 5,
                            child: Text(l10n.rarityValue(5)),
                          ),
                          DropdownMenuItem(
                            value: 4,
                            child: Text(l10n.rarityValue(4)),
                          ),
                          DropdownMenuItem(
                            value: 3,
                            child: Text(l10n.rarityValue(3)),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _rarity = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.itemType,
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
                      child: DropdownButton<WishItemType>(
                        value: _itemType,
                        dropdownColor: context.appColors.surfaceOverlay,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(
                            value: WishItemType.character,
                            child: Text(l10n.character),
                          ),
                          DropdownMenuItem(
                            value: WishItemType.weapon,
                            child: Text(l10n.weapon),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _itemType = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Validation Error Message
        if (validationError != null) ...[
          const SizedBox(height: AppSpacing.spacing16),
          Container(
            padding: const EdgeInsets.all(AppSpacing.spacing12),
            decoration: BoxDecoration(
              color: context.appColors.dangerBg,
              borderRadius: AppRadius.border8,
              border: Border.all(
                color: context.appColors.danger.withOpacity(0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: context.appColors.danger,
                  size: 16,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                Expanded(
                  child: Text(
                    validationError,
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.spacing16),

        // Accidental Entry Guard (Requirement 24)
        GestureDetector(
          onTap: () => setState(() => _confirmed = !_confirmed),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _confirmed,
                activeColor: context.appColors.goldAccent,
                onChanged: (val) => setState(() => _confirmed = val ?? false),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.confirmManualWish,
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacing24),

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
              label: l10n.addWish,
              variant: AppButtonVariant.primary,
              onPressed: isValid ? _save : null,
            ),
          ],
        ),
      ],
    );
  }

  String _localizedBannerName(AppLocalizations l10n, BannerType type) =>
      switch (type) {
        BannerType.characterEvent => l10n.characterEvent,
        BannerType.weaponEvent => l10n.weaponEvent,
        BannerType.standard => l10n.standardWish,
        BannerType.chronicled => l10n.chronicledBannerShort,
        BannerType.beginner => l10n.beginnerWish,
        _ => type.displayName,
      };
}
