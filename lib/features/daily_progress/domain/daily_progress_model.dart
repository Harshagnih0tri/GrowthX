/// Mirrors the backend's `daily_progress` table -- one row per user per
/// calendar day, holding a plain aggregate value for each activity
/// (study_hours, gym_completed, water_intake, sleep_hours, weight).
///
/// This is the shared model that Gym/Water/Study/Weight all read and
/// write through, since the backend has no per-entry tables for any of
/// those activities -- just this one row per day.
class DailyProgress {
  final String id;
  final DateTime progressDate;
  final double studyHours;
  final bool gymCompleted;
  final bool walkCompleted;
  final double waterIntake;
  final double sleepHours;
  final double weight;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DailyProgress({
    required this.id,
    required this.progressDate,
    required this.studyHours,
    required this.gymCompleted,
    required this.walkCompleted,
    required this.waterIntake,
    required this.sleepHours,
    required this.weight,
    required this.createdAt,
    required this.updatedAt,
  });

  bool isSameDate(DateTime other) =>
      progressDate.year == other.year &&
      progressDate.month == other.month &&
      progressDate.day == other.day;

  factory DailyProgress.fromJson(Map<String, dynamic> json) {
    return DailyProgress(
      id: json['id'].toString(),
      progressDate: DateTime.parse(json['progress_date']),
      studyHours: (json['study_hours'] as num? ?? 0).toDouble(),
      gymCompleted: json['gym_completed'] ?? false,
      walkCompleted: json['walk_completed'] ?? false,
      waterIntake: (json['water_intake'] as num? ?? 0).toDouble(),
      sleepHours: (json['sleep_hours'] as num? ?? 0).toDouble(),
      weight: (json['weight'] as num? ?? 0).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
