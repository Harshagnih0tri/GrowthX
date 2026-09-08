import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';

class WaterProgressCard extends StatelessWidget {
  final double currentLiters;
  final double goalLiters;

  const WaterProgressCard({
    super.key,
    required this.currentLiters,
    required this.goalLiters,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goalLiters == 0 ? 0.0 : (currentLiters / goalLiters).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
        boxShadow: AppColors.glow(AppColors.water, opacity: 0.2, blur: 30),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 168,
                height: 168,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.water.withValues(alpha: 0.18),
                      AppColors.water.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.surfaceBorder,
                  color: AppColors.water,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$percent%', style: AppTextStyles.displayLarge),
                  Text('of goal', style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '${currentLiters.toStringAsFixed(2)} L / ${goalLiters.toStringAsFixed(1)} L',
            style: AppTextStyles.title,
          ),
        ],
      ),
    );
  }
}
