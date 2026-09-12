import 'package:drift/drift.dart';

import '../../domain/models/banner_type.dart';
import '../mock_data.dart';
import 'app_database.dart';

/// Development-only demo seeding kept outside the production database library.
extension DemoDatabaseSeeder on AppDatabase {
  Future<void> seedDemoData() async {
    final existingAccounts = await accountDao.getAllAccounts();
    if (existingAccounts.isNotEmpty) return;

    await transaction(() async {
      for (final account in MockData.initialAccounts) {
        await accountDao.insertAccount(
          AccountsTableCompanion(
            id: Value(account.internalId),
            uid: Value(account.uid),
            server: Value(account.server),
            nickname: Value(account.nickname),
            customLabel: Value(account.label),
            createdAt: Value(account.createdAt),
            lastUsedAt: Value(account.lastUsedAt),
          ),
        );
      }

      final wishCompanions = MockData.generateMockWishes()
          .map(
            (wish) => WishesTableCompanion(
              id: Value(wish.id),
              accountId: Value(wish.accountId),
              externalWishId: Value(wish.externalWishId),
              time: Value(wish.time),
              itemName: Value(wish.itemName),
              itemId: Value(wish.itemId),
              itemType: Value(wish.itemType.name),
              rarity: Value(wish.rarity),
              gachaType: Value(wish.gachaType),
              bannerType: Value(switch (wish.bannerType) {
                BannerType.characterEvent => 'character_event',
                BannerType.weaponEvent => 'weapon_event',
                BannerType.standard => 'standard',
                BannerType.chronicled => 'chronicled',
                BannerType.beginner => 'beginner',
                _ => wish.bannerType.name,
              }),
              bannerName: Value(wish.bannerName),
              source: Value(wish.source.name),
              importSessionId: Value(wish.importSessionId),
              pity: Value(wish.pity),
              result: Value(wish.result.name),
              previousFiveStarName: Value(wish.previousFiveStarName),
              wishesSincePreviousFiveStar: Value(
                wish.wishesSincePreviousFiveStar,
              ),
              createdAt: Value(wish.createdAt),
            ),
          )
          .toList(growable: false);
      await wishDao.insertManyWishes(wishCompanions);

      await resourceDao.saveResources(
        ResourcesTableCompanion(
          accountId: const Value('acc_america_main'),
          primogems: Value(MockData.initialResources.primogems),
          intertwinedFates: Value(MockData.initialResources.intertwinedFates),
          acquaintFates: Value(MockData.initialResources.acquaintFates),
          starglitter: Value(MockData.initialResources.starglitter),
          genesisCrystals: Value(MockData.initialResources.genesisCrystals),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
      await resourceDao.saveResources(
        ResourcesTableCompanion(
          accountId: const Value('acc_europe_alt'),
          primogems: const Value(3200),
          intertwinedFates: const Value(5),
          acquaintFates: const Value(2),
          starglitter: const Value(10),
          genesisCrystals: const Value(0),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );

      for (final target in MockData.initialTargets) {
        await plannerDao.saveTarget(
          PlannerTargetsTableCompanion(
            id: Value(target.id),
            accountId: Value(target.accountId),
            name: Value(target.name),
            itemType: Value(target.itemType.name),
            desiredState: Value(target.desiredState),
            priority: Value(target.priority.name),
            estimatedDate: Value(target.estimatedDate),
            orderIndex: Value(target.orderIndex),
            note: Value(target.note),
            enabled: const Value(true),
            createdAt: Value(DateTime.now().toUtc()),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }

      for (final source in MockData.initialIncomeSources) {
        await plannerDao.saveIncomeSource(
          IncomeSourcesTableCompanion(
            id: Value(source.id),
            accountId: const Value('acc_america_main'),
            name: Value(source.name),
            amount: Value(source.amount),
            frequency: Value(source.frequency.name),
            startDate: Value(source.startDate),
            endDate: Value(source.endDate),
            isEnabled: Value(source.isEnabled),
            category: Value(source.category),
            createdAt: Value(DateTime.now().toUtc()),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }

      await settingsDao.saveSettings(
        SettingsTableCompanion(
          id: const Value('global'),
          isDarkMode: Value(MockData.initialSettings.isDarkMode),
          themeMode: Value(MockData.initialSettings.themePreference.name),
          language: Value(MockData.initialSettings.language.code),
          isAutoBackupEnabled: Value(
            MockData.initialSettings.isAutoBackupEnabled,
          ),
          maxManualSnapshots: Value(
            MockData.initialSettings.maxManualSnapshots,
          ),
          showRadiancePredictions: Value(
            MockData.initialSettings.showRadiancePredictions,
          ),
          collapseSidebar: Value(MockData.initialSettings.collapseSidebar),
          lastActiveAccountId: const Value('acc_america_main'),
        ),
      );
    });
  }
}
