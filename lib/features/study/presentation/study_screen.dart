import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../dashboard/presentation/widgets/summary_card.dart';
import '../../daily_progress/data/daily_progress_notifier.dart';
import '../data/study_notifier.dart';
import 'widgets/study_session_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/state/async_state.dart';
import '../../../shared/widgets/app_background.dart';

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  void _showAddMinutesDialog(BuildContext context, WidgetRef ref, double currentHours) {
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log Study Time'),
          content: TextField(
            controller: durationController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Duration (minutes)'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final minutes = int.tryParse(durationController.text.trim()) ?? 0;
                if (minutes > 0) {
                  final updatedHours = currentHours + (minutes / 60);
                  ref
                      .read(dailyProgressProvider.notifier)
                      .updateToday({'study_hours': updatedHours});
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayMinutes = ref.watch(todayStudyMinutesProvider);
    final todayProgress = ref.watch(todayProgressProvider);
    final history = ref.watch(dailyProgressProvider).dataOrNull ?? [];
    final recentDays = history.where((d) => d.studyHours > 0).take(10).toList();
    final hours = (todayMinutes / 60).floor();
    final minutes = todayMinutes % 60;

    return Scaffold(
      appBar: AppBar(title: const Text('Study')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMinutesDialog(context, ref, todayProgress?.studyHours ?? 0),
        icon: const Icon(Icons.add),
        label: const Text('Log Session'),
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Today'),
                const SizedBox(height: AppSpacing.md),
                SummaryCard(
                  icon: Icons.timer_rounded,
                  title: 'Time studied',
                  value: '${hours}h ${minutes}m',
                  color: AppColors.study,
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(title: 'Recent Days'),
                const SizedBox(height: AppSpacing.md),
                if (recentDays.isEmpty)
                  const EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'No study time logged',
                    subtitle: 'Tap "Log Session" to record your study time',
                  )
                else
                  for (final day in recentDays)
                    StudySessionTile(
                      subject: '${day.studyHours.toStringAsFixed(1)}h studied',
                      duration: '${(day.studyHours * 60).round()} min',
                      time:
                          '${day.progressDate.day}/${day.progressDate.month}/${day.progressDate.year}',
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
