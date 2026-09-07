import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/async_state.dart';
import '../../daily_progress/data/daily_progress_notifier.dart';
import '../data/chart_point.dart';

/// Study analytics, derived from the shared daily-progress history (one
/// study_hours total per day) instead of a list of named sessions --
/// the backend has no per-session or per-subject data, so "average
/// session length" and "top subject" no longer have anything to measure
/// and are replaced with day-level equivalents below.

final last7DaysStudyDataProvider = Provider<List<ChartPoint>>((ref) {
  final entries = ref.watch(dailyProgressProvider).dataOrNull ?? [];
  final now = DateTime.now();
  const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final today = DateTime(now.year, now.month, now.day);

  final List<ChartPoint> points = [];
  for (int i = 6; i >= 0; i--) {
    final day = today.subtract(Duration(days: i));
    final match = entries.where((e) => e.isSameDate(day));
    final minutes = match.isEmpty ? 0.0 : match.first.studyHours * 60;
    points.add(ChartPoint(label: dayLabels[day.weekday - 1], value: minutes));
  }
  return points;
});

final weeklyStudyTotalProvider = Provider<int>((ref) {
  final points = ref.watch(last7DaysStudyDataProvider);
  return points.fold<int>(0, (sum, p) => sum + p.value.round());
});

final monthlyStudyTotalProvider = Provider<int>((ref) {
  final entries = ref.watch(dailyProgressProvider).dataOrNull ?? [];
  final now = DateTime.now();
  final thisMonth =
      entries.where((e) => e.progressDate.year == now.year && e.progressDate.month == now.month);
  return thisMonth.fold<int>(0, (sum, e) => sum + (e.studyHours * 60).round());
});

/// Average minutes studied, across days that actually have study time
/// logged (replaces the old "average session duration").
final averageDailyStudyMinutesProvider = Provider<double>((ref) {
  final entries =
      (ref.watch(dailyProgressProvider).dataOrNull ?? []).where((e) => e.studyHours > 0).toList();
  if (entries.isEmpty) return 0;
  final total = entries.fold<double>(0, (sum, e) => sum + e.studyHours * 60);
  return total / entries.length;
});

/// The single best day logged so far, formatted as "Xh Ym" (replaces
/// the old "most studied subject", which no longer exists).
final bestStudyDayProvider = Provider<String>((ref) {
  final entries = ref.watch(dailyProgressProvider).dataOrNull ?? [];
  if (entries.isEmpty) return '--';
  final best = entries.reduce((a, b) => a.studyHours >= b.studyHours ? a : b);
  if (best.studyHours <= 0) return '--';
  final totalMinutes = (best.studyHours * 60).round();
  return '${(totalMinutes / 60).floor()}h ${totalMinutes % 60}m';
});
