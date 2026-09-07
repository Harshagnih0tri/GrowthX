import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/daily_progress_model.dart';

/// Talks to the backend's /daily-progress endpoints.
///
/// The backend models an entire day as ONE row (study_hours,
/// gym_completed, water_intake, sleep_hours, weight) rather than a list
/// of per-activity entries. This repository is the single place that
/// knows how to find or create "today's" row and patch individual
/// fields on it, so every daily-activity feature (gym/water/study/
/// weight) shares one source of truth instead of re-implementing this
/// lookup five times.
class DailyProgressRepository {
  final Dio _dio = ApiClient.dio;

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Every daily_progress row for the signed-in user, newest first.
  Future<List<DailyProgress>> getAll() async {
    try {
      final response = await _dio.get('/daily-progress');
      final List<dynamic> data = response.data;
      final entries = data.map((json) => DailyProgress.fromJson(json)).toList();
      entries.sort((a, b) => b.progressDate.compareTo(a.progressDate));
      return entries;
    } on DioException catch (e) {
      throw Exception('Failed to load daily progress: ${_errorMessage(e)}');
    }
  }

  Future<DailyProgress?> getByDate(DateTime date) async {
    final all = await getAll();
    for (final entry in all) {
      if (_isSameDate(entry.progressDate, date)) return entry;
    }
    return null;
  }

  Future<DailyProgress> _create(DateTime date, Map<String, dynamic> fields) async {
    try {
      final payload = {
        'progress_date': _dateOnly(date),
        ...fields,
      };
      final response = await _dio.post('/daily-progress', data: payload);
      return DailyProgress.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Failed to create today's progress: ${_errorMessage(e)}");
    }
  }

  Future<DailyProgress> _update(String id, Map<String, dynamic> fields) async {
    try {
      final response = await _dio.put('/daily-progress/$id', data: fields);
      return DailyProgress.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Failed to update today's progress: ${_errorMessage(e)}");
    }
  }

  /// Returns today's row, creating an empty one on the backend first if
  /// it doesn't exist yet.
  Future<DailyProgress> getOrCreateToday() async {
    final today = DateTime.now();
    final existing = await getByDate(today);
    if (existing != null) return existing;
    return _create(today, const {});
  }

  /// Patches one or more fields on today's row, creating the row first
  /// if needed. This is the single write path every feature
  /// (gym/water/study/weight) calls.
  Future<DailyProgress> upsertToday(Map<String, dynamic> fields) async {
    final today = DateTime.now();
    final existing = await getByDate(today);
    if (existing == null) {
      return _create(today, fields);
    }
    return _update(existing.id, fields);
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _errorMessage(DioException e) {
    if (e.response?.data is Map && e.response?.data['detail'] != null) {
      return e.response!.data['detail'].toString();
    }
    return e.message ?? 'Unknown network error';
  }
}
