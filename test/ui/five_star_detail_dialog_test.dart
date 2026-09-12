import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/features/wishes/presentation/widgets/five_star_detail_dialog.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';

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

  testWidgets(
    'featured pull with unknown prior state reports the truthful next guarantee',
    (tester) async {
      final time = DateTime.utc(2026, 7, 22);
      final answers = <AcquisitionContext>[];
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: FiveStarDetailDialog(
                  wish: Wish(
                    id: 'nocturne-first-visible',
                    accountId: 'acc1',
                    time: time,
                    itemName: 'Nocturno tras el Velo',
                    itemType: WishItemType.weapon,
                    rarity: 5,
                    gachaType: '302',
                    bannerType: BannerType.weaponEvent,
                    source: WishSource.automatic,
                    pity: 45,
                    result: WishResult.unknown,
                    featuredStatus: FeaturedStatus.featured,
                    acquisitionContext: AcquisitionContext.unknown,
                    createdAt: time,
                  ),
                  onAcquisitionContextChanged: (acquisitionContext) async {
                    answers.add(acquisitionContext);
                  },
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Won the 75/25?'), findsOneWidget);
      expect(find.text('75/25 (reset)'), findsOneWidget);
      expect(find.text('Unknown'), findsNothing);
      expect(find.text('Guaranteed (next 5★ is featured)'), findsNothing);
      expect(
        find.text(
          'Did you already have a guarantee before obtaining Nocturno tras el Velo?',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('confirm-acquisition-win-button')));
      await tester.pump();

      expect(answers, [AcquisitionContext.nonGuaranteedFeatured]);
      expect(find.text('Won 75/25'), findsOneWidget);
      expect(find.text('Won 75/25 ✓'), findsOneWidget);
    },
  );

  testWidgets('cross-game unknown five-star asks for a truthful outcome', (
    tester,
  ) async {
    final answers = <AcquisitionContext>[];
    final time = DateTime.utc(2026, 9, 1);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: FiveStarDetailDialog(
                wish: Wish(
                  gameId: GameId.zenlessZoneZero,
                  id: 'zzz-first-s-rank',
                  accountId: 'zzz-account',
                  time: time,
                  itemName: 'Test Agent',
                  itemType: WishItemType.character,
                  rarity: 5,
                  gachaType: '2',
                  bannerType: BannerType.zzzExclusive,
                  source: WishSource.automatic,
                  pity: 42,
                  createdAt: time,
                ),
                onAcquisitionContextChanged: (answer) async {
                  answers.add(answer);
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('acquisition-confirmation-card')), findsOne);
    expect(find.text('What happened when you obtained Test Agent?'), findsOne);
    expect(find.byKey(const Key('confirm-acquisition-loss-button')), findsOne);

    await tester.tap(find.byKey(const Key('confirm-acquisition-loss-button')));
    await tester.pump();
    expect(answers, [AcquisitionContext.offBannerLoss]);
    expect(find.text('Lost 50/50 ✓'), findsOne);
  });
}
