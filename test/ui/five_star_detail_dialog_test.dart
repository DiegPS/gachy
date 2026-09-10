import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/features/wishes/presentation/widgets/five_star_detail_dialog.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('Radiance candidate can be confirmed and corrected', (
    tester,
  ) async {
    final time = DateTime.utc(2026, 8, 25);
    final wish = Wish(
      id: 'odette-radiance',
      accountId: 'acc1',
      externalWishId: 'hoyo-odette',
      time: time,
      itemName: 'Odette',
      itemType: WishItemType.character,
      rarity: 5,
      gachaType: '301',
      bannerType: BannerType.characterEvent,
      source: WishSource.automatic,
      pity: 78,
      result: WishResult.featured,
      radianceResolution: RadianceResolution.possible,
      radianceReviewSuggested: true,
      createdAt: time,
    );
    final answers = <RadianceResolution>[];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: FiveStarDetailDialog(
                wish: wish,
                onRadianceResolutionChanged: (resolution) async {
                  answers.add(resolution);
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('radiance-confirmation-card')), findsOneWidget);
    expect(
      find.text('Did Capturing Radiance trigger for Odette?'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('confirm-radiance-button')));
    await tester.pump();
    expect(answers, [RadianceResolution.confirmed]);
    expect(find.text('Pink animation confirmed for Odette.'), findsOneWidget);
    expect(find.text('Capturing Radiance'), findsOneWidget);

    await tester.tap(find.byKey(const Key('deny-radiance-button')));
    await tester.pump();
    expect(answers, [
      RadianceResolution.confirmed,
      RadianceResolution.notTriggered,
    ]);
    expect(
      find.text('Normal gold animation confirmed for Odette.'),
      findsOneWidget,
    );
  });

  testWidgets('Ineligible featured pull does not ask for confirmation', (
    tester,
  ) async {
    final time = DateTime.utc(2026, 8, 25);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FiveStarDetailDialog(
            wish: Wish(
              id: 'normal-win',
              accountId: 'acc1',
              time: time,
              itemName: 'Odette',
              itemType: WishItemType.character,
              rarity: 5,
              gachaType: '301',
              bannerType: BannerType.characterEvent,
              source: WishSource.automatic,
              pity: 78,
              result: WishResult.featured,
              radianceResolution: RadianceResolution.possible,
              createdAt: time,
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('radiance-confirmation-card')), findsNothing);
  });
}
