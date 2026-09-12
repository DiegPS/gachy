import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';
import 'package:gachy/ui/components/app_badge.dart';

void main() {
  testWidgets(
    'shows a green 75/25 question while weapon acquisition is unresolved',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => AppBadge.wishOutcome(
                context,
                WishResult.unknown,
                featuredStatus: FeaturedStatus.featured,
                acquisitionContext: AcquisitionContext.unknown,
                bannerType: BannerType.weaponEvent,
                isDetailedMode: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('¿Ganó el 75/25?'), findsOneWidget);
      expect(find.text('Desconocido'), findsNothing);
      expect(
        tester.widget<AppBadge>(find.byType(AppBadge)).variant,
        AppBadgeVariant.success,
      );
    },
  );

  testWidgets('shows a gold 75/25 badge after the win is confirmed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => AppBadge.wishOutcome(
              context,
              WishResult.featured,
              featuredStatus: FeaturedStatus.featured,
              acquisitionContext: AcquisitionContext.nonGuaranteedFeatured,
              bannerType: BannerType.weaponEvent,
            ),
          ),
        ),
      ),
    );

    expect(find.text('75/25 ganado'), findsOneWidget);
    expect(
      tester.widget<AppBadge>(find.byType(AppBadge)).variant,
      AppBadgeVariant.gold,
    );
  });
}
