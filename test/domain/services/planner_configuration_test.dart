import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/income_source.dart';
import 'package:gachy/domain/services/planner_configuration.dart';

void main() {
  final start = DateTime.utc(2026, 9, 10);
  IncomeSource source(IncomeFrequency frequency) => IncomeSource(
    id: 'income',
    name: 'Income',
    amount: 160,
    frequency: frequency,
    startDate: start,
    endDate: start.add(const Duration(days: 100)),
    isEnabled: true,
  );

  test(
    'daily payments use the configured calendar even halfway through a day',
    () {
      final income = source(IncomeFrequency.daily);
      expect(
        income.calculateProjectedPrimogems(
          start.add(const Duration(days: 1)),
          now: start.add(const Duration(hours: 12)),
        ),
        160,
      );
      expect(
        income.calculateProjectedPrimogems(
          start.add(const Duration(hours: 23)),
          now: start,
        ),
        0,
      );
      expect(
        income
            .copyWith(isEnabled: false)
            .calculateProjectedPrimogems(
              start.add(const Duration(days: 20)),
              now: start,
            ),
        0,
      );
    },
  );

  test(
    'patch income cannot be spent before completing a configured period',
    () {
      final income = source(IncomeFrequency.perPatch);
      expect(
        income.calculateProjectedPrimogems(
          start.add(const Duration(days: 1)),
          now: start,
        ),
        0,
      );
      expect(
        income.calculateProjectedPrimogems(
          start.add(const Duration(days: 42)),
          now: start,
        ),
        160,
      );
      expect(
        income.calculateProjectedPrimogems(
          start.add(const Duration(days: 84)),
          now: start,
        ),
        320,
      );
    },
  );

  test('one-time payments telescope across deadlines and never repeat', () {
    final income = source(IncomeFrequency.oneTime)
        .copyWith(startDate: start.add(const Duration(days: 2)));
    final middle = start.add(const Duration(days: 2));
    final end = start.add(const Duration(days: 3));
    expect(
      income.calculateProjectedPrimogemsBetween(
        start,
        middle,
        referenceNow: start,
      ),
      160,
    );
    expect(
      income.calculateProjectedPrimogemsBetween(
        middle,
        end,
        referenceNow: start,
      ),
      0,
    );
    expect(income.calculateProjectedPrimogems(end, now: end), 0);
  });

  test('income validation rejects invalid ranges and nonpositive amounts', () {
    const configuration = PlannerConfiguration();
    expect(
      configuration.validateIncome(
        source(IncomeFrequency.daily).copyWith(amount: -1),
      ),
      PlannerValidationIssue.amount,
    );
    expect(
      configuration.validateIncome(
        source(IncomeFrequency.daily)
            .copyWith(endDate: start.subtract(const Duration(days: 1))),
      ),
      PlannerValidationIssue.dates,
    );
    expect(
      configuration.validateIncome(
        source(IncomeFrequency.daily).copyWith(name: ' '),
      ),
      PlannerValidationIssue.name,
    );
  });
}
