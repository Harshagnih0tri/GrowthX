import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../weight/data/weight_notifier.dart';
import '../data/chart_point.dart';

/// Weight trend/change analytics, derived from the shared daily-progress
/// history (one weight reading per day) via weightHistoryProvider,
/// instead of a list of per-entry WeightEntry records.

final weightTrendDataProvider = Provider<List<ChartPoint>>((ref) {
  final history = ref.watch(weightHistoryProvider); // newest first
  if (history.isEmpty) return [];

  final chronological = history.reversed.toList();
  final recent = chronological.length > 10
      ? chronological.sublist(chronological.length - 10)
      : chronological;

  return recent.map((e) {
    final label = '${e.progressDate.day}/${e.progressDate.month}';
    return ChartPoint(label: label, value: e.weight);
  }).toList();
});

final weeklyWeightChangeProvider = Provider<double?>((ref) {
  final history = ref.watch(weightHistoryProvider);
  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));

  final currentEntries = history.where((e) => e.progressDate.isAfter(weekAgo)).toList();
  if (currentEntries.isEmpty || history.isEmpty) return null;

  final oldestThisWeek = currentEntries.last;
  final latest = history.first;
  if (oldestThisWeek.id == latest.id) return null;

  return latest.weight - oldestThisWeek.weight;
});

final monthlyWeightChangeProvider = Provider<double?>((ref) {
  final history = ref.watch(weightHistoryProvider);
  final now = DateTime.now();
  final monthAgo = DateTime(now.year, now.month - 1, now.day);

  final currentEntries = history.where((e) => e.progressDate.isAfter(monthAgo)).toList();
  if (currentEntries.isEmpty || history.isEmpty) return null;

  final oldestThisMonth = currentEntries.last;
  final latest = history.first;
  if (oldestThisMonth.id == latest.id) return null;

  return latest.weight - oldestThisMonth.weight;
});
