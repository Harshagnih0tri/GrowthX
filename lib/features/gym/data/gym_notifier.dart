import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/async_state.dart';
import '../../daily_progress/data/daily_progress_notifier.dart';
import '../../daily_progress/domain/daily_progress_model.dart';

/// Gym is now just today's `gym_completed` flag on the shared
/// daily-progress row -- the backend has no per-workout data (no
/// exercise name, sets, reps or calories), so there is nothing to list,
/// only a done/not-done status per day.
final todayWorkoutStatusProvider = Provider<String>((ref) {
  final today = ref.watch(todayProgressProvider);
  return (today?.gymCompleted ?? false) ? 'Done' : 'Pending';
});

/// Gym completion for the last 7 calendar days, oldest first.
final gymWeekStripProvider = Provider<List<bool>>((ref) {
  final entries = ref.watch(dailyProgressProvider).dataOrNull ?? <DailyProgress>[];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  return [
    for (int i = 6; i >= 0; i--) _completedOn(entries, today.subtract(Duration(days: i))),
  ];
});

bool _completedOn(List<DailyProgress> entries, DateTime day) {
  for (final entry in entries) {
    if (entry.isSameDate(day)) return entry.gymCompleted;
  }
  return false;
}
