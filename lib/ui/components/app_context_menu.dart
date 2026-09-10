import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppContextMenuItem {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool isDestructive;

  const AppContextMenuItem({
    required this.label,
    this.icon,
    required this.onTap,
    this.isDestructive = false,
  });
}

class AppContextMenu {
  AppContextMenu._();

  static Future<void> show({
    required BuildContext context,
    required Offset position,
    required List<AppContextMenuItem> items,
  }) async {
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final selected = await showMenu<int>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(position.dx, position.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      color: context.appColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.border8,
        side: BorderSide(color: context.appColors.borderCard),
      ),
      elevation: 8,
      items: [
        for (int i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 36,
            child: Row(
              children: [
                if (items[i].icon != null) ...[
                  Icon(
                    items[i].icon,
                    size: 15,
                    color: items[i].isDestructive
                        ? context.appColors.danger
                        : context.appColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                ],
                Text(
                  items[i].label,
                  style: AppTypography.labelLarge.copyWith(
                    color: items[i].isDestructive
                        ? context.appColors.danger
                        : context.appColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    if (selected != null && selected >= 0 && selected < items.length) {
      items[selected].onTap();
    }
  }
}
