import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../daily_progress/data/daily_progress_notifier.dart';

/// Study is now the `study_hours` field on today's shared daily-progress
/// row -- the backend has no per-session or per-subject data, just a
/// single running total of hours for the day.
final todayStudyMinutesProvider = Provider<int>((ref) {
  final today = ref.watch(todayProgressProvider);
  return ((today?.studyHours ?? 0) * 60).round();
});
