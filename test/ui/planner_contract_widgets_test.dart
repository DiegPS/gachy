import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/core/time/clock_provider.dart';
import 'package:gachy/data/database/database_provider.dart';
import 'package:gachy/data/reference/banner_entry.dart';
import 'package:gachy/domain/models/planner_target.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/pity_status.dart';
import 'package:gachy/domain/models/resource_state.dart';
import 'package:gachy/domain/services/planner_engine.dart';
import 'package:gachy/features/accounts/presentation/account_switcher_dialog.dart';
import 'package:gachy/features/accounts/providers/account_provider.dart';
import 'package:gachy/features/overview/providers/overview_provider.dart';
import 'package:gachy/features/planner/providers/planner_provider.dart';
import 'package:gachy/features/planner/presentation/widgets/income_sources_dialog.dart';
import 'package:gachy/features/planner/presentation/widgets/target_editor_dialog.dart';
import 'package:gachy/features/planner/presentation/widgets/scenario_matrix_card.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';
import 'package:gachy/ui/components/app_button.dart';
import 'package:gachy/ui/components/app_date_time_field.dart';
import 'package:gachy/ui/layout/app_shell.dart';
import 'package:gachy/ui/theme/app_theme.dart';

import '../support/fixture_repository_bundle.dart';

void main() {
  final now = DateTime.utc(2026, 9, 10);
  void size(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget app(Widget body) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.darkTheme,
    home: Scaffold(body: body),
  );

  testWidgets('a fresh account can create, edit and delete an income source', (
    tester,
  ) async {
    size(tester);
    final fixtures = createFixtureRepositoryBundle();
    final account = fixtures.initialActiveAccount!;
    final repo = fixtures.planner;
    for (final source in await repo.getIncomeSources(account.internalId)) {
      await repo.deleteIncomeSource(source.id);
    }
    final bundle = RepositoryOverrides(
      accounts: fixtures.accounts,
      backups: fixtures.backups,
      planner: repo,
      resources: fixtures.resources,
      settings: fixtures.settings,
      wishes: fixtures.wishes,
      initialActiveAccount: account,
    );
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(bundle),
        clockProvider.overrideWithValue(() => now),
        currentWeaponBannerProvider.overrideWith((ref) async => null),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: app(
          Builder(
            builder: (context) => AppButton(
              label: 'open',
              onPressed: () => IncomeSourcesDialog.show(context),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aún no hay fuentes'), findsOneWidget);
    await tester.tap(find.text('Añadir fuente de ingresos'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Ingreso personal');
    await tester.enterText(find.byType(TextField).at(1), '160');
    await tester.tap(find.byType(Switch).last);
    await tester.pump();
    await tester.tap(find.text('Guardar configuración'));
    await tester.pumpAndSettle();
    expect(
      (await repo.getIncomeSources(account.internalId)).single.amount,
      160,
    );
    expect(
      (await repo.getIncomeSources(account.internalId)).single.isEnabled,
      isTrue,
    );
    await tester.tap(find.byTooltip('Editar fuente de ingresos'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '320');
    await tester.tap(find.text('Guardar configuración'));
    await tester.pumpAndSettle();
    expect(
      (await repo.getIncomeSources(account.internalId)).single.amount,
      320,
    );
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(await repo.getIncomeSources(account.internalId), isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  });

  testWidgets(
    'target editor saves explicit banner identity and preserves order',
    (tester) async {
      size(tester);
      final fixtures = createFixtureRepositoryBundle();
      final banner = BannerEntry.universal(
        id: 'test_banner',
        version: 'test',
        phase: 1,
        gachaType: '302',
        featuredItemId: '11501',
        featuredName: 'Test weapon',
        universalStartUtc: now,
        universalEndUtc: now.add(const Duration(days: 7)),
      );
      final existing = PlannerTarget(
        id: 'editable',
        accountId: fixtures.initialActiveAccount!.internalId,
        name: 'Test weapon',
        itemType: WishItemType.weapon,
        priority: TargetPriority.hardLock,
        availableFrom: now,
        deadline: now.add(const Duration(days: 21)),
        orderIndex: 8,
      );
      await fixtures.planner.saveTarget(existing);
      final container = ProviderContainer(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(fixtures),
          clockProvider.overrideWithValue(() => now),
          plannerBannerCatalogProvider.overrideWith((ref) async => [banner]),
          currentWeaponBannerProvider.overrideWith((ref) async => null),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: app(
            Builder(
              builder: (context) => AppButton(
                label: 'open',
                onPressed: () =>
                    TargetEditorDialog.show(context, target: existing),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDateTimeField), findsNWidgets(2));
      await tester.tap(find.byType(DropdownButtonFormField<bool>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fechas de banner conocido').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test weapon · test / 1').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar objetivo'));
      await tester.pumpAndSettle();
      final saved = (await fixtures.planner.getTargets(existing.accountId))
          .firstWhere((t) => t.id == existing.id);
      expect(saved.bannerInstanceId, banner.id);
      expect(saved.canonicalItemId, '11501');
      expect(saved.deadline, banner.getEndUtc());
      expect(saved.orderIndex, 8);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      container.dispose();
    },
  );

  testWidgets(
    'single-attempt editor validates copies at minimum height and saves manual dates',
    (tester) async {
      size(tester);
      tester.view.physicalSize = const Size(1100, 700);
      final fixtures = createFixtureRepositoryBundle();
      final target = PlannerTarget(
        id: 'single',
        accountId: fixtures.initialActiveAccount!.internalId,
        name: 'Single target',
        itemType: WishItemType.character,
        priority: TargetPriority.oneShot,
        currentCopies: 0,
        desiredCopies: 7,
        dateSource: TargetDateSource.manual,
        availableFrom: now,
        deadline: now.add(const Duration(days: 21)),
      );
      await fixtures.planner.saveTarget(target);
      final container = ProviderContainer(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(fixtures),
          clockProvider.overrideWithValue(() => now),
          plannerBannerCatalogProvider.overrideWith((ref) async => []),
          currentWeaponBannerProvider.overrideWith((ref) async => null),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: app(
            Builder(
              builder: (context) => AppButton(
                label: 'open',
                onPressed: () =>
                    TargetEditorDialog.show(context, target: target),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      var save = find.widgetWithText(AppButton, 'Guardar objetivo');
      expect(tester.widget<AppButton>(save).onPressed, isNull);
      expect(
        find.textContaining('Un intento solo puede aspirar'),
        findsOneWidget,
      );
      final goal = find.byType(DropdownButtonFormField<int>).last;
      await tester.ensureVisible(goal);
      await tester.tap(goal);
      await tester.pumpAndSettle();
      await tester.tap(find.text('C0').last);
      await tester.pumpAndSettle();
      final deadline = now.add(const Duration(days: 45));
      tester
          .widget<AppDateTimeField>(find.byType(AppDateTimeField).last)
          .onChanged!(deadline);
      await tester.pump();
      save = find.widgetWithText(AppButton, 'Guardar objetivo');
      expect(tester.widget<AppButton>(save).onPressed, isNotNull);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final saved = (await fixtures.planner.getTargets(target.accountId))
          .firstWhere((t) => t.id == target.id);
      expect(saved.desiredCopies, 1);
      expect(saved.deadline, deadline);
      expect(saved.dateSource, TargetDateSource.manual);
      expect(saved.bannerInstanceId, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      container.dispose();
    },
  );

  testWidgets(
    'single-attempt matrix distinguishes cycle confidence from item success',
    (tester) async {
      size(tester);
      final target = PlannerTarget(
        id: 'one',
        accountId: 'a',
        name: 'Weapon',
        itemType: WishItemType.weapon,
        priority: TargetPriority.oneShot,
        availableFrom: now,
        deadline: now.add(const Duration(days: 1)),
      );
      final result = const PlannerEngine().evaluatePlan(
        targets: [target],
        currentResources: const ResourceState(intertwinedFates: 80),
        characterPity: const BannerPityInfo(
          bannerType: BannerType.characterEvent,
          currentPity: 0,
          fourStarPity: 0,
          guaranteeState: GuaranteeState.notGuaranteed,
        ),
        weaponPity: const BannerPityInfo(
          bannerType: BannerType.weaponEvent,
          currentPity: 0,
          fourStarPity: 0,
          guaranteeState: GuaranteeState.notGuaranteed,
        ),
        incomeSources: [],
        now: now,
      );
      await tester.pumpWidget(
        app(ScenarioMatrixCard(planResult: result.targetResults.single)),
      );
      expect(
        find.textContaining('coste hasta el próximo 5 estrellas'),
        findsOneWidget,
      );
      expect(find.text('Límite mecánico de garantía'), findsNothing);
      expect(find.textContaining('37.5%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Alt+A opens accounts and the palette creates a snapshot', (
    tester,
  ) async {
    size(tester);
    tester.view.physicalSize = const Size(1920, 1080);
    final fixtures = createFixtureRepositoryBundle();
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(fixtures),
        activeAccountBootstrapProvider.overrideWith((ref) async => null),
        currentCharacterBannersProvider.overrideWith((ref) async => []),
        currentWeaponBannerProvider.overrideWith((ref) async => null),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: app(const AppShell()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    expect(find.byType(AccountSwitcherDialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    final before = (await fixtures.backups.getSnapshots()).length;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Crear punto de recuperación',
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect((await fixtures.backups.getSnapshots()).length, before + 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  });
}
