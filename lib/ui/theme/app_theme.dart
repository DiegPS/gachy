import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppTheme {
  AppTheme._();
  static ThemeData get darkTheme =>
      _build(Brightness.dark, AppColorTokens.dark);
  static ThemeData get lightTheme =>
      _build(Brightness.light, AppColorTokens.light);

  static ThemeData _build(Brightness brightness, AppColorTokens colors) =>
      ThemeData(
        useMaterial3: true,
        brightness: brightness,
        scaffoldBackgroundColor: colors.background,
        fontFamily: AppTypography.fontFamily,
        extensions: [colors],
        colorScheme: ColorScheme(
          brightness: brightness,
          primary: colors.goldAccent,
          onPrimary: colors.textInverse,
          secondary: colors.goldAccentLight,
          onSecondary: colors.textInverse,
          error: colors.danger,
          onError: colors.textInverse,
          surface: colors.surface,
          onSurface: colors.textPrimary,
        ),
        canvasColor: colors.surface,
        cardColor: colors.surfaceCard,
        dividerColor: colors.borderSubtle,
        focusColor: colors.goldAccent.withOpacity(0.18),
        hoverColor: colors.goldAccent.withOpacity(0.08),
        tooltipTheme: TooltipThemeData(
          decoration: BoxDecoration(
            color: colors.surfaceOverlay,
            borderRadius: AppRadius.border6,
            border: Border.all(color: colors.borderCard),
            boxShadow: AppShadows.subtle,
          ),
          textStyle: AppTypography.bodySmall.copyWith(
            color: colors.textPrimary,
          ),
          waitDuration: const Duration(milliseconds: 350),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.border12,
            side: BorderSide(color: colors.borderCard),
          ),
          elevation: 16,
        ),
        scrollbarTheme: ScrollbarThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.dragged)
                ? colors.goldAccent.withOpacity(0.5)
                : colors.borderHighlight.withOpacity(0.6),
          ),
          trackColor: WidgetStateProperty.all(Colors.transparent),
          radius: AppRadius.radiusFull,
          thickness: WidgetStateProperty.all(6),
        ),
      );
}
