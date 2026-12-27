import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/theme/app_theme.dart';

class LevelDetailSheet extends StatelessWidget {
  final AdventureLevel level;
  final bool isUnlocked;

  const LevelDetailSheet({
    super.key,
    required this.level,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.secondaryText.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title & Type Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${level.levelNumber}',
                      style: AppTheme.numericTextStyle.copyWith(
                        color: AppColors.primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: level.type == LevelType.boss
                      ? AppColors.errorRed.withOpacity(0.12)
                      : (level.type == LevelType.reward
                          ? AppColors.rewardGold.withOpacity(0.12)
                          : AppColors.primaryBlue.withOpacity(0.12)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  level.type == LevelType.boss
                      ? '👑 Boss'
                      : (level.type == LevelType.reward ? '🎁 Reward' : level.difficulty),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: level.type == LevelType.boss
                        ? AppColors.errorRed
                        : (level.type == LevelType.reward
                            ? AppColors.rewardGold
                            : AppColors.primaryBlue),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Level Details Info Grid
          Row(
            children: [
              Expanded(
                child: _DetailBox(
                  icon: Icons.quiz_outlined,
                  label: 'Questions',
                  value: '${level.questionCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DetailBox(
                  icon: Icons.timer_outlined,
                  label: 'Time Limit',
                  value: '${level.timeLimitSeconds}s',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DetailBox(
                  icon: Icons.verified_outlined,
                  label: 'Passing Acc',
                  value: '${level.passingAccuracy.toInt()}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isUnlocked
                  ? () {
                      Navigator.pop(context);
                      context.push('/gameplay', extra: {
                        'level': level,
                        'mode': 'adventure',
                      });
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                disabledBackgroundColor: AppColors.secondaryText.withOpacity(0.2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                isUnlocked ? 'Start Level ➔' : 'Locked (Complete Level ${level.levelNumber - 1})',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.numericTextStyle.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
