import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/tokens/app_tokens.dart';

class FirstRunOnboarding extends StatelessWidget {
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;
  final VoidCallback? onAddAccount;

  const FirstRunOnboarding({
    super.key,
    this.onSyncFromGenshin,
    this.onImportUigf,
    required this.onAddAccount,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) {
        final compact = viewport.maxWidth < 720;
        final horizontalPadding = compact
            ? AppSpacing.spacing20
            : AppSpacing.spacing32;
        final verticalPadding = compact
            ? AppSpacing.spacing20
            : AppSpacing.spacing24;
        final roomyDesktop =
            viewport.maxWidth >= 820 &&
            viewport.maxHeight.isFinite &&
            viewport.maxHeight >= 720;
        final padding = EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        );
        final hero = _Hero(
          onSyncFromGenshin: onSyncFromGenshin,
          onImportUigf: onImportUigf,
          onAddAccount: onAddAccount,
        );

        if (roomyDesktop) {
          return Padding(
            padding: padding,
            child: Column(
              key: const Key('overview-onboarding'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: hero),
                const SizedBox(height: AppSpacing.spacing24),
                const _BenefitStrip(),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: padding,
          child: Column(
            key: const Key('overview-onboarding'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (viewport.maxWidth - horizontalPadding * 2 >= 820)
                SizedBox(height: 600, child: hero)
              else
                hero,
              const SizedBox(height: AppSpacing.spacing24),
              const _BenefitStrip(),
            ],
          ),
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;
  final VoidCallback? onAddAccount;

  const _Hero({
    required this.onSyncFromGenshin,
    required this.onImportUigf,
    required this.onAddAccount,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = constraints.maxWidth >= 820;
        final copy = _HeroCopy(
          onSyncFromGenshin: onSyncFromGenshin,
          onImportUigf: onImportUigf,
          onAddAccount: onAddAccount,
        );
        const visual = _BrandVisual();

        if (!sideBySide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              copy,
              const SizedBox(height: AppSpacing.spacing24),
              const SizedBox(height: 260, child: visual),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 11,
              child: Align(alignment: Alignment.centerLeft, child: copy),
            ),
            const SizedBox(width: AppSpacing.spacing32),
            const Expanded(flex: 9, child: visual),
          ],
        );
      },
    );
  }
}

class _HeroCopy extends StatelessWidget {
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;
  final VoidCallback? onAddAccount;

  const _HeroCopy({
    required this.onSyncFromGenshin,
    required this.onImportUigf,
    required this.onAddAccount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 570),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onboardingEyebrow,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              color: context.appColors.goldAccentLight,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing16),
          Text(
            l10n.onboardingTitle,
            style: AppTypography.displayLarge.copyWith(
              color: context.appColors.textPrimary,
              fontSize: 40,
              height: 1.08,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.9,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing16),
          Text(
            l10n.onboardingBody,
            style: AppTypography.bodyLarge.copyWith(
              color: context.appColors.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  color: context.appColors.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: Text(
                  l10n.onboardingPrivacy,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing24),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 320, maxWidth: 390),
            child: FilledButton(
              key: const Key('onboarding-primary-action'),
              onPressed: onSyncFromGenshin,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing20,
                ),
                backgroundColor: context.appColors.goldAccent,
                foregroundColor: context.appColors.textInverse,
                disabledBackgroundColor: context.appColors.borderSubtle,
                disabledForegroundColor: context.appColors.textMuted,
                textStyle: AppTypography.labelLarge.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.border8,
                ),
              ),
              child: Text(l10n.onboardingPrimaryAction),
            ),
          ),
          const SizedBox(height: AppSpacing.spacing8),
          Wrap(
            spacing: AppSpacing.spacing16,
            runSpacing: AppSpacing.spacing2,
            children: [
              _TextAction(
                key: const Key('onboarding-import-uigf'),
                label: l10n.importExistingUigf,
                onPressed: onImportUigf,
              ),
              _TextAction(
                key: const Key('onboarding-add-account'),
                label: l10n.addNewAccountProfile,
                onPressed: onAddAccount,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing6),
          Text(
            l10n.onboardingLocalHint,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _TextAction({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: EdgeInsets.zero,
        foregroundColor: context.appColors.textSecondary,
        disabledForegroundColor: context.appColors.textMuted,
        textStyle: AppTypography.labelLarge.copyWith(
          decoration: TextDecoration.underline,
          decorationColor: context.appColors.borderHighlight,
          decorationThickness: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(label),
    );
  }
}

class _BrandVisual extends StatelessWidget {
  const _BrandVisual();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Semantics(
      image: true,
      label: l10n.onboardingIllustrationDescription,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          key: const Key('onboarding-brand-visual'),
          child: CustomPaint(
            painter: _GachyConstellationPainter(
              gold: colors.goldAccent,
              goldLight: colors.goldAccentLight,
              violet: colors.rarity4,
              blue: colors.info,
              line: colors.borderHighlight,
              surface: colors.surfaceCard,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _GachyConstellationPainter extends CustomPainter {
  final Color gold;
  final Color goldLight;
  final Color violet;
  final Color blue;
  final Color line;
  final Color surface;

  const _GachyConstellationPainter({
    required this.gold,
    required this.goldLight,
    required this.violet,
    required this.blue,
    required this.line,
    required this.surface,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 500, size.height / 410);
    final center = Offset(size.width * 0.52, size.height * 0.48);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    final guide = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = line.withOpacity(0.38);
    final bright = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = gold.withOpacity(0.82);

    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 142),
      -math.pi * 0.76,
      math.pi * 1.36,
      false,
      guide,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 116),
      -math.pi * 0.52,
      math.pi * 0.86,
      false,
      bright,
    );

    final orbitPoints = <Offset>[
      const Offset(-126, -68),
      const Offset(-70, -132),
      const Offset(42, -139),
      const Offset(126, -72),
      const Offset(132, 54),
      const Offset(54, 132),
      const Offset(-92, 112),
    ];
    for (var index = 0; index < orbitPoints.length - 1; index++) {
      canvas.drawLine(orbitPoints[index], orbitPoints[index + 1], guide);
    }
    for (var index = 0; index < orbitPoints.length; index++) {
      final color = switch (index % 3) {
        0 => gold,
        1 => violet,
        _ => blue,
      };
      canvas.drawCircle(
        orbitPoints[index],
        index == 3 ? 5.5 : 3.2,
        Paint()..color = color,
      );
    }

    _drawTicket(canvas, const Offset(-102, -24), -0.16, violet, 0.82);
    _drawTicket(canvas, const Offset(-72, 18), 0.08, blue, 0.92);
    _drawTicket(canvas, const Offset(-34, 56), -0.08, gold, 1.0);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = line.withOpacity(0.28);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(78, 22), radius: 70),
      -math.pi * 0.72,
      math.pi * 1.44,
      false,
      ring,
    );
    ring.color = gold;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(78, 22), radius: 70),
      -math.pi * 0.72,
      math.pi * 1.03,
      false,
      ring,
    );
    _drawStar(canvas, const Offset(78, 22), 29, goldLight);
    _drawStar(canvas, const Offset(166, -112), 10, blue);
    _drawStar(canvas, const Offset(-164, 74), 8, violet);
    _drawStar(canvas, const Offset(176, 104), 6, gold);

    canvas.restore();
  }

  void _drawTicket(
    Canvas canvas,
    Offset center,
    double rotation,
    Color color,
    double opacity,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final ticket = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-62, -23, 124, 46),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      ticket,
      Paint()
        ..style = PaintingStyle.fill
        ..color = surface.withOpacity(0.94),
    );
    canvas.drawRRect(
      ticket,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withOpacity(opacity),
    );
    canvas.drawLine(
      const Offset(-34, -18),
      const Offset(-34, 18),
      Paint()
        ..strokeWidth = 1
        ..color = color.withOpacity(0.55),
    );
    _drawStar(canvas, const Offset(16, 0), 10, color);
    canvas.restore();
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    for (var index = 0; index < 8; index++) {
      final angle = -math.pi / 2 + index * math.pi / 4;
      final distance = index.isEven ? radius : radius * 0.22;
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * distance;
      index == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _GachyConstellationPainter oldDelegate) {
    return oldDelegate.gold != gold ||
        oldDelegate.goldLight != goldLight ||
        oldDelegate.violet != violet ||
        oldDelegate.blue != blue ||
        oldDelegate.line != line ||
        oldDelegate.surface != surface;
  }
}

class _BenefitStrip extends StatelessWidget {
  const _BenefitStrip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      l10n.onboardingSyncTitle,
      l10n.onboardingPityTitle,
      l10n.onboardingArchiveTitle,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720;
        final text = AppTypography.labelLarge.copyWith(
          color: context.appColors.textSecondary,
          fontWeight: FontWeight.w600,
        );

        if (!horizontal) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0) const SizedBox(height: AppSpacing.spacing10),
                Text(items[index], style: text),
              ],
            ],
          );
        }

        return Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing16),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: context.appColors.borderSubtle),
            ),
          ),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing20,
                    ),
                    child: Text(
                      '·',
                      style: text.copyWith(color: context.appColors.goldAccent),
                    ),
                  ),
                Expanded(child: Text(items[index], style: text)),
              ],
            ],
          ),
        );
      },
    );
  }
}
