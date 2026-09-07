import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../daily_progress/data/daily_progress_notifier.dart';

/// Water is now the `water_intake` field (in litres) on today's shared
/// daily-progress row -- the backend has no per-glass/per-time entries,
/// just a single running total for the day.
const double dailyWaterGoalLiters = 3.0;

final todayWaterTotalProvider = Provider<double>((ref) {
  final today = ref.watch(todayProgressProvider);
  return today?.waterIntake ?? 0;
});
