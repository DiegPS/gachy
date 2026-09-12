import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/curious_insights.dart';
import '../../../domain/services/curious_insights_calculator.dart';
import '../../wishes/providers/wish_history_provider.dart';
import '../../accounts/providers/account_provider.dart';
import '../../../data/reference/server_time_helper.dart';
import '../../../domain/games/game_id.dart';

export '../../../domain/models/curious_insights.dart';
export '../../../domain/services/curious_insights_calculator.dart';

final curiousInsightsCalculatorProvider = Provider<CuriousInsightsCalculator>((
  ref,
) {
  return const CuriousInsightsCalculator();
});

/// Pure derived state calculated directly from the active account's wish stream.
final curiousInsightsProvider = Provider<CuriousInsightsData>((ref) {
  final wishesAsync = ref.watch(allWishesForAccountProvider);
  final wishes = wishesAsync.value ?? [];
  final calculator = ref.watch(curiousInsightsCalculatorProvider);
  final account = ref.watch(activeAccountProvider);
  return calculator.compute(
    wishes,
    serverUtcOffsetHours: ServerTimeHelper.getUtcOffsetHours(
      server: account?.server,
      uid: account?.uid,
      gameId: account?.gameId ?? GameId.genshinImpact,
    ),
  );
});
