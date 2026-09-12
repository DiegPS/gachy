import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/repositories/drift/drift_planner_repository.dart';
import 'package:gachy/domain/models/planner_target.dart';
import 'package:gachy/domain/models/income_source.dart';
import 'package:gachy/domain/models/wish.dart';

void main() {
  final now = DateTime.utc(2026, 9, 10);
  Future<void> account(AppDatabase db, String id) =>
      db.accountDao.insertAccount(
        AccountsTableCompanion.insert(
          id: id,
          uid: id == 'a' ? '600000001' : '600000002',
          createdAt: now,
          lastUsedAt: now,
        ),
      );
  PlannerTarget target() => PlannerTarget(
    id: 'target',
    accountId: 'a',
    name: 'Weapon',
    itemType: WishItemType.weapon,
    canonicalItemId: '11501',
    bannerInstanceId: 'banner',
    priority: TargetPriority.hardLock,
    dateSource: TargetDateSource.officialBanner,
    availableFrom: now,
    deadline: now.add(const Duration(days: 10)),
  );

  test('target identities and edited income survive reopening and remain account scoped', () async {
    final dir = await Directory.systemTemp.createTemp('planner_persistence_');
    final file = File('${dir.path}/state.db');
    var db = AppDatabase(NativeDatabase(file));
    await account(db, 'a');
    await account(db, 'b');
    var repo = DriftPlannerRepository(db);
    await repo.saveTarget(target());
    final income = IncomeSource(
      id: 'income',
      name: 'Custom event',
      amount: 640,
      frequency: IncomeFrequency.oneTime,
      startDate: now,
      endDate: now,
      isEnabled: false,
    );
    await repo.saveIncomeSource('a', income);
    await repo.saveIncomeSource(
      'a',
      income.copyWith(amount: 800, isEnabled: true),
    );
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    repo = DriftPlannerRepository(db);
    final saved = (await repo.getTargets('a')).single;
    expect(saved.canonicalItemId, '11501');
    expect(saved.bannerInstanceId, 'banner');
    expect(saved.deadline, target().deadline);
    expect((await repo.getIncomeSources('a')).single.amount, 800);
    expect((await repo.getIncomeSources('a')).single.isEnabled, isTrue);
    expect(await repo.getIncomeSources('b'), isEmpty);
    await repo.deleteIncomeSource('income');
    expect(await repo.getIncomeSources('a'), isEmpty);
    await db.close();
    await dir.delete(recursive: true);
  });
}
