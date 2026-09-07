import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/async_state.dart';
import '../../daily_progress/data/daily_progress_notifier.dart';
import '../../daily_progress/domain/daily_progress_model.dart';

/// Weight is now the `weight` field on today's shared daily-progress
/// row. History and trend come from every day's row that has a
/// non-zero weight reading -- the backend has no per-entry table, just
/// one weight value per day.
final weightHistoryProvider = Provider<List<DailyProgress>>((ref) {
  final entries = ref.watch(dailyProgressProvider).dataOrNull ?? <DailyProgress>[];
  return entries.where((e) => e.weight > 0).toList(); // already newest-first
});

final latestWeightProvider = Provider<double?>((ref) {
  final history = ref.watch(weightHistoryProvider);
  if (history.isEmpty) return null;
  return history.first.weight;
});

final weightChangeProvider = Provider<double?>((ref) {
  final history = ref.watch(weightHistoryProvider);
  if (history.length < 2) return null;
  return history[0].weight - history[1].weight;
});
