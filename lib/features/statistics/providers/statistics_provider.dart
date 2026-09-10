import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/services/statistics_calculator.dart';
import '../../wishes/providers/wish_history_provider.dart';

export '../../../domain/services/statistics_calculator.dart';

final statisticsCalculatorProvider = Provider<StatisticsCalculator>((ref) {
  return const StatisticsCalculator();
});

/// Pure derived state calculated directly from the active account's wish stream.
final statisticsProvider = Provider<StatisticsData>((ref) {
  final wishesAsync = ref.watch(allWishesForAccountProvider);
  final wishes = wishesAsync.value ?? [];
  final calculator = ref.watch(statisticsCalculatorProvider);
  return calculator.computeStatistics(wishes);
});
