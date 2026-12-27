import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header handle
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Title & Type Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LEVEL ${level.levelNumber}',
                      style: AppTheme.numericTextStyle.copyWith(
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      level.title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: textThemeColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: level.type == LevelType.boss
                      ? AppColors.errorRed.withOpacity(0.15)
                      : (level.type == LevelType.reward
                          ? AppColors.rewardGold.withOpacity(0.15)
                          : const Color(0xFF2563EB).withOpacity(0.15)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: level.type == LevelType.boss
                        ? AppColors.errorRed
                        : (level.type == LevelType.reward
                            ? AppColors.rewardGold
                            : const Color(0xFF2563EB)),
                    width: 1.2,
                  ),
                ),
                child: Text(
                  level.type == LevelType.boss
                      ? '👑 Boss Stage'
                      : (level.type == LevelType.reward ? '🎁 Reward Stage' : '⭐ Level Stage'),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    color: level.type == LevelType.boss
                        ? AppColors.errorRed
                        : (level.type == LevelType.reward
                            ? AppColors.rewardGold
                            : const Color(0xFF2563EB)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Level Details Info Grid in 3D Cards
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

          // 3D Neumorphic Start / Locked Button
          if (isUnlocked)
            Neumorphic3DCard(
              gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
              borderRadius: 20,
              height: 54,
              onTap: () {
                Navigator.pop(context);
                context.push('/gameplay', extra: {
                  'level': level,
                  'mode': 'adventure',
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'START LEVEL ➔',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_rounded, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'LOCKED (Complete Level ${level.levelNumber - 1})',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: const Color(0xFF2563EB)),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.numericTextStyle.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white60 : AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
