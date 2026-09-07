import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/presentation/widgets/summary_card.dart';
import '../../daily_progress/data/daily_progress_notifier.dart';
import '../data/gym_notifier.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class GymScreen extends ConsumerWidget {
  const GymScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(todayWorkoutStatusProvider);
    final weekStrip = ref.watch(gymWeekStripProvider);
    final isDone = status == 'Done';

    return Scaffold(
      appBar: AppBar(title: const Text('Gym')),
      body: SafeArea(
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
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => ref
                      .read(dailyProgressProvider.notifier)
                      .updateToday({'gym_completed': !isDone}),
                  icon: Icon(isDone ? Icons.undo_rounded : Icons.check_circle_rounded),
                  label: Text(isDone ? 'Mark as not done' : "Mark today's workout done"),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(title: 'Last 7 Days'),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final done in weekStrip)
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: done ? AppColors.gym : AppColors.surfaceBorder,
                        shape: BoxShape.circle,
                      ),
                      child: done
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
