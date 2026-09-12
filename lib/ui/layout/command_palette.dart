import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_tokens.dart';
import '../../l10n/generated/app_localizations.dart';

class CommandAction {
  final String title;
  final String category;
  final IconData icon;
  final SingleActivator? activator;
  String? get shortcut => activator == null
      ? null
      : [
          if (activator!.control) 'Ctrl',
          if (activator!.alt) 'Alt',
          if (activator!.shift) 'Shift',
          activator!.trigger.keyLabel,
        ].join('+');
  final VoidCallback onSelect;

  const CommandAction({
    required this.title,
    required this.category,
    required this.icon,
    this.activator,
    required this.onSelect,
  });
}

class CommandPaletteDialog extends StatefulWidget {
  final List<CommandAction> actions;

  const CommandPaletteDialog({super.key, required this.actions});

  static Future<void> show(BuildContext context, List<CommandAction> actions) {
    return showDialog(
      context: context,
      barrierColor: const Color(0x99000000),
      builder: (ctx) => CommandPaletteDialog(actions: actions),
    );
  }

  @override
  State<CommandPaletteDialog> createState() => _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends State<CommandPaletteDialog> {
  final _searchController = TextEditingController();
  late final FocusNode _textFocusNode = FocusNode(
    onKeyEvent: _handleFocusKeyEvent,
  );
  int _selectedIndex = 0;
  List<CommandAction> _filteredActions = [];

  @override
  void initState() {
    super.initState();
    _filteredActions = widget.actions;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _textFocusNode.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filteredActions = widget.actions;
      } else {
        final q = query.trim().toLowerCase();
        _filteredActions = widget.actions
            .where(
              (a) =>
                  a.title.toLowerCase().contains(q) ||
                  a.category.toLowerCase().contains(q),
            )
            .toList();
      }
      _selectedIndex = 0;
    });
  }

  KeyEventResult _handleFocusKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        if (_filteredActions.isNotEmpty) {
          setState(() {
            _selectedIndex = (_selectedIndex + 1) % _filteredActions.length;
          });
          return KeyEventResult.handled;
        }
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        if (_filteredActions.isNotEmpty) {
          setState(() {
            _selectedIndex =
                (_selectedIndex - 1 + _filteredActions.length) %
                _filteredActions.length;
          });
          return KeyEventResult.handled;
        }
      } else if (event.logicalKey == LogicalKeyboardKey.enter) {
        if (_filteredActions.isNotEmpty &&
            _selectedIndex >= 0 &&
            _selectedIndex < _filteredActions.length) {
          final action = _filteredActions[_selectedIndex];
          Navigator.of(context).pop();
          action.onSelect();
          return KeyEventResult.handled;
        }
      } else if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.of(context).pop();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 560,
          constraints: const BoxConstraints(maxHeight: 460),
          margin: const EdgeInsets.all(AppSpacing.spacing24),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: AppRadius.border16,
            border: Border.all(color: context.appColors.borderCard),
            boxShadow: AppShadows.dialog,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Search Input Header
              Padding(
                padding: const EdgeInsets.all(AppSpacing.spacing16),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: context.appColors.goldAccent,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.spacing12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _textFocusNode,
                        autofocus: true,
                        onChanged: _onSearch,
                        style: AppTypography.titleMedium.copyWith(
                          color: context.appColors.textPrimary,
                          fontWeight: FontWeight.normal,
                        ),
                        cursorColor: context.appColors.goldAccent,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: l10n.typeAction,
                          hintStyle: AppTypography.titleMedium.copyWith(
                            color: context.appColors.textMuted,
                            fontWeight: FontWeight.normal,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceCard,
                        borderRadius: AppRadius.border4,
                        border: Border.all(
                          color: context.appColors.borderSubtle,
                        ),
                      ),
                      child: Text(
                        'ESC',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),

              // Action items list
              Flexible(
                child: _filteredActions.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.spacing32),
                        child: Text(
                          l10n.noMatchingCommands,
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.appColors.textMuted,
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.spacing8,
                        ),
                        itemCount: _filteredActions.length,
                        itemBuilder: (context, index) {
                          final action = _filteredActions[index];
                          final isSelected = index == _selectedIndex;

                          return MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onEnter: (_) =>
                                setState(() => _selectedIndex = index),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(context).pop();
                                action.onSelect();
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.spacing8,
                                  vertical: AppSpacing.spacing2,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.spacing12,
                                  vertical: AppSpacing.spacing8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? context.appColors.surfaceCardHover
                                      : Colors.transparent,
                                  borderRadius: AppRadius.border8,
                                  border: isSelected
                                      ? Border.all(
                                          color: context.appColors.goldAccent
                                              .withOpacity(0.3),
                                        )
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      action.icon,
                                      size: 16,
                                      color: isSelected
                                          ? context.appColors.goldAccent
                                          : context.appColors.textSecondary,
                                    ),
                                    const SizedBox(width: AppSpacing.spacing12),
                                    Expanded(
                                      child: Text(
                                        action.title,
                                        style: AppTypography.labelLarge
                                            .copyWith(
                                              color: isSelected
                                                  ? context
                                                        .appColors
                                                        .goldAccentLight
                                                  : context
                                                        .appColors
                                                        .textPrimary,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                    if (action.shortcut != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              context.appColors.surfaceActive,
                                          borderRadius: AppRadius.border4,
                                        ),
                                        child: Text(
                                          action.shortcut!,
                                          style: AppTypography.labelSmall
                                              .copyWith(
                                                color:
                                                    context.appColors.textMuted,
                                                fontSize: 10,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
