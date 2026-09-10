import 'package:flutter/material.dart';

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  final Color background, backgroundElevated, surface, surfaceCard;
  final Color surfaceCardHover, surfaceActive, surfaceOverlay;
  final Color borderSubtle, borderCard, borderHighlight;
  final Color textPrimary, textSecondary, textMuted, textInverse;
  final Color goldAccent, goldAccentLight, goldAccentGlow, goldDark;
  final Color rarity5, rarity5Bg, rarity5Border;
  final Color rarity4, rarity4Bg, rarity4Border;
  final Color rarity3, rarity3Bg, rarity3Border;
  final Color success, successBg, warning, warningBg;
  final Color danger, dangerBg, info, infoBg;
  final Color radiance, radianceBg, radianceBorder;

  const AppColorTokens({
    required this.background,
    required this.backgroundElevated,
    required this.surface,
    required this.surfaceCard,
    required this.surfaceCardHover,
    required this.surfaceActive,
    required this.surfaceOverlay,
    required this.borderSubtle,
    required this.borderCard,
    required this.borderHighlight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textInverse,
    required this.goldAccent,
    required this.goldAccentLight,
    required this.goldAccentGlow,
    required this.goldDark,
    required this.rarity5,
    required this.rarity5Bg,
    required this.rarity5Border,
    required this.rarity4,
    required this.rarity4Bg,
    required this.rarity4Border,
    required this.rarity3,
    required this.rarity3Bg,
    required this.rarity3Border,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.danger,
    required this.dangerBg,
    required this.info,
    required this.infoBg,
    required this.radiance,
    required this.radianceBg,
    required this.radianceBorder,
  });

  static const dark = AppColorTokens(
    background: Color(0xFF0C101A),
    backgroundElevated: Color(0xFF101624),
    surface: Color(0xFF151D2D),
    surfaceCard: Color(0xFF1A2438),
    surfaceCardHover: Color(0xFF222F48),
    surfaceActive: Color(0xFF273652),
    surfaceOverlay: Color(0xF0101624),
    borderSubtle: Color(0xFF222F46),
    borderCard: Color(0xFF283854),
    borderHighlight: Color(0xFF3B5075),
    textPrimary: Color(0xFFECE6DC),
    textSecondary: Color(0xFFAAA69E),
    textMuted: Color(0xFF8B93A1),
    textInverse: Color(0xFF0C101A),
    goldAccent: Color(0xFFD4AF37),
    goldAccentLight: Color(0xFFE8CA6B),
    goldAccentGlow: Color(0x33D4AF37),
    goldDark: Color(0xFF8A6F1D),
    rarity5: Color(0xFFF39C12),
    rarity5Bg: Color(0x24F39C12),
    rarity5Border: Color(0x66F39C12),
    rarity4: Color(0xFFA259FF),
    rarity4Bg: Color(0x22A259FF),
    rarity4Border: Color(0x55A259FF),
    rarity3: Color(0xFF6E9BD1),
    rarity3Bg: Color(0x1E5B8AC4),
    rarity3Border: Color(0x445B8AC4),
    success: Color(0xFF34D399),
    successBg: Color(0x2234D399),
    warning: Color(0xFFFBBF24),
    warningBg: Color(0x22FBBF24),
    danger: Color(0xFFF87171),
    dangerBg: Color(0x22F87171),
    info: Color(0xFF60A5FA),
    infoBg: Color(0x2260A5FA),
    radiance: Color(0xFFFF8AD8),
    radianceBg: Color(0x33FF5CBD),
    radianceBorder: Color(0xCCFF66C4),
  );

  static const light = AppColorTokens(
    background: Color(0xFFF4F1EA),
    backgroundElevated: Color(0xFFFAF8F3),
    surface: Color(0xFFE9E5DC),
    surfaceCard: Color(0xFFFFFDF8),
    surfaceCardHover: Color(0xFFF3EEE3),
    surfaceActive: Color(0xFFE8DFC9),
    surfaceOverlay: Color(0xF8FFFDF8),
    borderSubtle: Color(0xFFD8D1C3),
    borderCard: Color(0xFFC9C0AF),
    borderHighlight: Color(0xFF9C8C6C),
    textPrimary: Color(0xFF202633),
    textSecondary: Color(0xFF4F5867),
    textMuted: Color(0xFF687181),
    textInverse: Color(0xFFFFFDF8),
    goldAccent: Color(0xFF8A6710),
    goldAccentLight: Color(0xFF73550B),
    goldAccentGlow: Color(0x268A6710),
    goldDark: Color(0xFF624906),
    rarity5: Color(0xFF9A5C00),
    rarity5Bg: Color(0x1F9A5C00),
    rarity5Border: Color(0x669A5C00),
    rarity4: Color(0xFF7135B5),
    rarity4Bg: Color(0x187135B5),
    rarity4Border: Color(0x557135B5),
    rarity3: Color(0xFF315E91),
    rarity3Bg: Color(0x18315E91),
    rarity3Border: Color(0x44315E91),
    success: Color(0xFF087A55),
    successBg: Color(0x19087A55),
    warning: Color(0xFF8A5B00),
    warningBg: Color(0x198A5B00),
    danger: Color(0xFFB42332),
    dangerBg: Color(0x19B42332),
    info: Color(0xFF1769AA),
    infoBg: Color(0x191769AA),
    radiance: Color(0xFF982260),
    radianceBg: Color(0x1F982260),
    radianceBorder: Color(0x99982260),
  );

  @override
  AppColorTokens copyWith() => this;
  @override
  AppColorTokens lerp(covariant AppColorTokens? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// Shared control dimensions. Colors must always come from
/// `context.appColors`, never from mutable process-global state.
class ColorPalette {
  ColorPalette._();
  static const double heightCompact = 28, heightRegular = 36, heightLarge = 44;
}

extension AppThemeColors on BuildContext {
  AppColorTokens get appColors {
    final theme = Theme.of(this);
    return theme.extension<AppColorTokens>() ??
        (theme.brightness == Brightness.dark
            ? AppColorTokens.dark
            : AppColorTokens.light);
  }
}
