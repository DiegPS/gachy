import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/curious_insights.dart';
import 'package:gachy/domain/models/pity_status.dart';
import 'package:gachy/domain/models/planner_state_machine.dart';
import 'package:gachy/domain/models/planner_target.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/services/planner_engine.dart';
import 'package:gachy/features/planner/presentation/widgets/target_list_view.dart';
import 'package:gachy/l10n/game_localizations.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';
import 'package:gachy/l10n/generated/app_localizations_es.dart';
import 'package:gachy/ui/components/app_table.dart';
import 'package:gachy/ui/theme/app_theme.dart';

void main() {
  test('Spanish localizes every HSR and ZZZ banner type', () {
    final l10n = AppLocalizationsEs();

    expect(
      localizedBannerType(l10n, BannerType.hsrCharacterEvent),
      'Salto de evento de personaje',
    );
    expect(
      localizedBannerType(l10n, BannerType.hsrLightConeEvent),
      'Salto de evento de cono de luz',
    );
    expect(
      localizedBannerType(l10n, BannerType.hsrCollaborationCharacter),
      'Salto de colaboración de personaje',
    );
    expect(
      localizedBannerType(l10n, BannerType.hsrCollaborationLightCone),
      'Salto de colaboración de cono de luz',
    );
    expect(localizedBannerType(l10n, BannerType.hsrStandard), 'Salto estelar');
    expect(
      localizedBannerType(l10n, BannerType.hsrDeparture),
      'Salto de partida',
    );
    expect(
      localizedBannerType(l10n, BannerType.zzzExclusive),
      'Canal exclusivo',
    );
    expect(
      localizedBannerType(l10n, BannerType.zzzWEngine),
      'Canal de amplificadores',
    );
    expect(localizedBannerType(l10n, BannerType.zzzStable), 'Canal estable');
    expect(localizedBannerType(l10n, BannerType.zzzBangboo), 'Canal Bangbú');
  });

  test('generic stored banner names localize while proper names survive', () {
    final l10n = AppLocalizationsEs();

    expect(
      localizedWishBannerName(
        l10n,
        BannerType.hsrCharacterEvent,
        'Character Event Warp',
      ),
      'Salto de evento de personaje',
    );
    expect(
      localizedWishBannerName(
        l10n,
        BannerType.characterEvent,
        'Reign of Serenity',
      ),
      'Reign of Serenity',
    );
  });

  test('HSR and ZZZ statistics copy does not leak Genshin lore', () {
    final l10n = AppLocalizationsEs();

    expect(
      localizedChroniclesTitle(l10n, GameId.honkaiStarRail),
      'Crónicas y curiosidades del Expreso Astral',
    );
    expect(
      localizedWalletTitle(l10n, GameId.zenlessZoneZero),
      'Billetera de Nueva Eridu',
    );
    expect(localizedCurrencyName(l10n, GameId.honkaiStarRail), 'Jade estelar');
    final unluckyTitle = localizedPlayerTitle(
      l10n,
      PlayerTitleKind.honoraryBennett,
      GameId.zenlessZoneZero,
    );
    expect(unluckyTitle.title, '✦ Espíritu inquebrantable ✦');
    expect(unluckyTitle.title, isNot(contains('Bennett')));
    expect(unluckyTitle.subtitle, isNot(contains('Teyvat')));
  });

  testWidgets('AppTable scrolls horizontally below its minimum width', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SizedBox(
            width: 832,
            height: 400,
            child: AppTable(
              minimumWidth: 1120,
              columns: const [
                AppTableColumn(title: 'A', width: 450),
                AppTableColumn(title: 'B', width: 440),
                AppTableColumn(title: 'C'),
              ],
              itemCount: 1,
              rowBuilder: (_, _, _, _) => const Row(
                children: [
                  SizedBox(width: 450, child: Text('A')),
                  SizedBox(width: 440, child: Text('B')),
                  Expanded(child: Text('C')),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long planner target names remain constrained', (tester) async {
    final target = PlannerTarget(
      id: 'long-name',
      accountId: 'account',
      name: 'Este es un nombre de objetivo deliberadamente larguísimo para verificar el diseño responsivo',
      itemType: WishItemType.weapon,
      priority: TargetPriority.hardLock,
      currentCopies: 0,
      desiredCopies: 5,
      dateSource: TargetDateSource.manual,
      availableFrom: DateTime(2026, 9, 1),
      deadline: DateTime(2026, 9, 30),
    );
    final result = TargetPlanResult(
      target: target,
      pullsNeeded: const ScenarioPulls(
        expected: 100,
        safe: 120,
        badLuck: 140,
        worstCase: 160,
      ),
      cumulativeWishesNeededWorstCase: 160,
      cumulativeExpectedPulls: 100,
      projectedAvailableWishes: 200,
      currentExecutableWishes: 20,
      projectedIncomeWishes: 180,
      feasibility: TargetFeasibility.safe,
      verdictTitle: 'Safe',
      verdictDescription: 'Safe',
      stateDistributionAfter: const StateDistribution([]),
      characterStateAfterWorstCase: const CharacterPlannerState(
        currentPity: 0,
        guaranteeState: GuaranteeState.notGuaranteed,
      ),
      weaponStateAfterWorstCase: const WeaponPlannerState(currentPity: 0),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SizedBox(
              width: 832,
              child: TargetListView(
                targetPlans: [result],
                onDeleteTarget: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(
      find.textContaining('Este es un nombre de objetivo'),
    );
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });
}
