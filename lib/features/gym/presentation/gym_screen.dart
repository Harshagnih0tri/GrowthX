import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/presentation/widgets/summary_card.dart';
import '../../daily_progress/data/daily_progress_notifier.dart';
import '../data/gym_notifier.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_background.dart';

const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class GymScreen extends ConsumerWidget {
  const GymScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(todayWorkoutStatusProvider);
    final weekStrip = ref.watch(gymWeekStripProvider);
    final isDone = status == 'Done';
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Gym')),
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
                  icon: Icons.fitness_center_rounded,
                  title: 'Status',
                  value: status,
                  color: AppColors.gym,
                  progress: isDone ? 1.0 : 0.0,
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: AppColors.glow(AppColors.gym, opacity: 0.3, blur: 22),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => ref
                        .read(dailyProgressProvider.notifier)
                        .updateToday({'gym_completed': !isDone}),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.gym),
                    icon: Icon(isDone ? Icons.undo_rounded : Icons.check_circle_rounded),
                    label: Text(isDone ? 'Mark as not done' : "Mark today's workout done"),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(title: 'Last 7 Days'),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.surfaceBorder, width: 1),
                    boxShadow: AppColors.glow(AppColors.gym, opacity: 0.1, blur: 20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (int i = 0; i < weekStrip.length; i++)
                        _DayIndicator(
                          label: _weekdayLetters[today.subtract(Duration(days: weekStrip.length - 1 - i)).weekday - 1],
                          done: weekStrip[i],
                          isToday: i == weekStrip.length - 1,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayIndicator extends StatelessWidget {
  final String label;
  final bool done;
  final bool isToday;

  const _DayIndicator({required this.label, required this.done, required this.isToday});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: isToday ? AppColors.gym : AppColors.textTertiary,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: done ? AppColors.gym : AppColors.surfaceBorder,
            shape: BoxShape.circle,
            boxShadow: done
                ? [
                    BoxShadow(
                      color: AppColors.gym.withValues(alpha: 0.45),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
            border: isToday && !done ? Border.all(color: AppColors.gym, width: 1.5) : null,
          ),
          child: done
              ? const Icon(Icons.check, color: Colors.white, size: 18)
              : null,
        ),
      ],
    );
  }
}
