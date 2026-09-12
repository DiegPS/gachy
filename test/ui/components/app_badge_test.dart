import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';
import 'package:gachy/ui/components/app_badge.dart';

void main() {
  testWidgets(
    'shows promotional instead of unknown when only acquisition context is unknown',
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
                isDetailedMode: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Promocional'), findsOneWidget);
      expect(find.text('Desconocido'), findsNothing);
    },
  );
}
