import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// Refresh time-dependent views while the desktop app stays open. Features can
// additionally schedule their exact boundaries using the same injectable clock.
final currentTimeProvider = Provider<DateTime>((ref) {
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(clockProvider)().toUtc();
});
