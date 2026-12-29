import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
          border: Border.all(
            color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
            width: 1.5.w,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header handle
            Center(
              child: Container(
                width: 44.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ),
            SizedBox(height: 18.h),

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
                          fontSize: 13.sp,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          level.title,
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            color: textThemeColor,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: level.type == LevelType.boss
                        ? AppColors.errorRed.withOpacity(0.15)
                        : (level.type == LevelType.reward
                            ? AppColors.rewardGold.withOpacity(0.15)
                            : const Color(0xFF2563EB).withOpacity(0.15)),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: level.type == LevelType.boss
                          ? AppColors.errorRed
                          : (level.type == LevelType.reward
                              ? AppColors.rewardGold
                              : const Color(0xFF2563EB)),
                      width: 1.2.w,
                    ),
                  ),
                  child: Text(
                    level.type == LevelType.boss
                        ? '👑 Boss Stage'
                        : (level.type == LevelType.reward ? '🎁 Reward Stage' : '⭐ Level Stage'),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12.sp,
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
            SizedBox(height: 20.h),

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
                SizedBox(width: 10.w),
                Expanded(
                  child: _DetailBox(
                    icon: Icons.timer_outlined,
                    label: 'Time Limit',
                    value: '${level.timeLimitSeconds}s',
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _DetailBox(
                    icon: Icons.verified_outlined,
                    label: 'Passing Acc',
                    value: '${level.passingAccuracy.toInt()}%',
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // 3D Neumorphic Start / Locked Button
            if (isUnlocked)
              Neumorphic3DCard(
                gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                borderRadius: 20.r,
                height: 54.h,
                onTap: () {
                  Navigator.pop(context);
                  context.push('/gameplay', extra: {
                    'level': level,
                    'mode': 'adventure',
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28.r),
                    SizedBox(width: 8.w),
                    Text(
                      'START LEVEL ➔',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        shadows: const [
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
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_rounded, size: 20.r, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Text(
                      'LOCKED (Complete Level ${level.levelNumber - 1})',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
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
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22.r, color: const Color(0xFF2563EB)),
          SizedBox(height: 4.h),
          Text(
            value,
            style: AppTheme.numericTextStyle.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white60 : AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
