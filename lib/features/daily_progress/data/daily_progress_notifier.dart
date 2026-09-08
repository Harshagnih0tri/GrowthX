import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/async_state.dart';
import '../domain/daily_progress_model.dart';
import 'daily_progress_repository.dart';

/// Holds every daily_progress row for the signed-in user (newest first).
///
/// This is the single shared state that Gym, Water, Study, Weight and
/// the Analytics screens all read from -- there is only one "day"
/// record on the backend, so there's only one list to keep in sync.
class DailyProgressNotifier extends StateNotifier<AsyncValue<List<DailyProgress>>> {
  final DailyProgressRepository _repository = DailyProgressRepository();

  DailyProgressNotifier() : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final entries = await _repository.getAll();
      state = AsyncValue.data(entries);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Patches one or more fields on today's row (e.g. {'gym_completed':
  /// true} or {'water_intake': 1.5}) and refreshes the shared list.
  Future<void> updateToday(Map<String, dynamic> fields) async {
    try {
      await _repository.upsertToday(fields);
      await load();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final dailyProgressProvider =
    StateNotifierProvider.autoDispose<DailyProgressNotifier, AsyncValue<List<DailyProgress>>>(
  (ref) => DailyProgressNotifier(),
);

/// Today's row, or null if nothing has been logged yet today.
final todayProgressProvider = Provider<DailyProgress?>((ref) {
  final entries = ref.watch(dailyProgressProvider).dataOrNull ?? [];
  final now = DateTime.now();
  for (final entry in entries) {
    if (entry.isSameDate(now)) return entry;
  }
  return null;
});
