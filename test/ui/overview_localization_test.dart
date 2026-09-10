import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/resource_state.dart';
import 'package:wish_tracker/domain/models/resource_summary.dart';
import 'package:wish_tracker/features/overview/presentation/widgets/hero_pity_card.dart';
import 'package:wish_tracker/features/overview/presentation/widgets/savings_summary_card.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('overview release-critical cards render fully in Spanish', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final resources = ResourceSummary.fromResources(
      const ResourceState(
        primogems: 1600,
        intertwinedFates: 2,
        starglitter: 10,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                const HeroPityCard(
                  pityInfo: BannerPityInfo(
                    bannerType: BannerType.characterEvent,
                    currentPity: 48,
                    fourStarPity: 3,
                    guaranteeState: GuaranteeState.guaranteed,
                  ),
                ),
                SavingsSummaryCard(
                  resources: resources,
                  hasPlannerTarget: false,
                  onEdit: () {},
                  onOpenPlanner: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gachapón promocional de personaje'), findsOneWidget);
    expect(find.text('Garantizado'), findsOneWidget);
    expect(find.text('Reservas de deseos'), findsOneWidget);
    expect(find.text('Protogemas'), findsOneWidget);
    expect(find.text('Sin objetivo configurado'), findsOneWidget);
    expect(find.text('Character Event Wish'), findsNothing);
    expect(find.text('Wish Reserves'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
