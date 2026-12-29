import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/adventure_data.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/models/quiz_result.dart';
import '../../../../core/models/rank_system.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

class LevelResultsScreen extends StatelessWidget {
  final QuizResult result;
  final AdventureLevel? level;
  final String mode;
  final String topic;
  final int stars;
  final bool wasPromoted;
  final RankInfo? newRank;

  const LevelResultsScreen({
    super.key,
    required this.result,
    this.level,
    required this.mode,
    required this.topic,
    this.stars = 0,
    this.wasPromoted = false,
    this.newRank,
  });

  @override
  Widget build(BuildContext context) {
    final isPassed = result.accuracyPercentage >= 70.0 || stars > 0;
    final isAdventure = mode == 'adventure';
    final nextLevel = (isAdventure && level != null) ? AdventureData.getLevel(level!.levelNumber + 1) : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Summary'),
        automaticallyImplyLeading: false,
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              children: [
                // Rank Promotion Banner
                if (wasPromoted && newRank != null) ...[
                  Neumorphic3DCard(
                    gradientColors: [newRank!.primaryColor, newRank!.badgeColor],
                    borderRadius: 24.r,
                    margin: EdgeInsets.only(bottom: 20.h),
                    padding: EdgeInsets.all(18.r),
                    child: Column(
                      children: [
                        Text('🏆 RANK PROMOTION! 🏆', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.sp)),
                        SizedBox(height: 8.h),
                        Icon(newRank!.icon, size: 50.r, color: Colors.white),
                        SizedBox(height: 8.h),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'PROMOTED TO ${newRank!.fullRankTitle.toUpperCase()}!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18.sp),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Next Rank Goal: Reach Level ${newRank!.endLevel + 1}',
                          style: TextStyle(color: Colors.white70, fontSize: 11.5.sp, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],

                // 3D Header Card with Stars
                Neumorphic3DCard(
                  gradientColors: isPassed
                      ? const [Color(0xFF059669), Color(0xFF10B981)]
                      : const [Color(0xFFDC2626), Color(0xFFEF4444)],
                  borderRadius: 26.r,
                  padding: EdgeInsets.all(20.r),
                  child: Column(
                    children: [
                      // 3 Star Display
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final isEarned = index < stars;
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5.w),
                            child: Icon(
                              isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 42.r,
                              color: isEarned ? const Color(0xFFFBBF24) : Colors.white38,
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 10.h),

                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          isPassed ? 'STAGE PASSED 🎉' : 'REQUIRES 70% ACCURACY TO PASS 💪',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5.sp,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),

                      // Accuracy Percentage
                      Text(
                        '${result.accuracyPercentage.round()}%',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontSize: 44.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: const [
                            Shadow(color: Colors.black38, offset: Offset(0, 3), blurRadius: 6),
                          ],
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Accuracy Target: 70%',
                        style: TextStyle(color: Colors.white70, fontSize: 11.5.sp, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // Metrics Grid
                Row(
                  children: [
                    Expanded(
                      child: _ResultStatBox(
                        label: 'Correct Answers',
                        value: '${result.correctCount}/${result.totalQuestions}',
                        icon: Icons.check_circle_rounded,
                        color: const Color(0xFF10B981),
                        isDark: isDark,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _ResultStatBox(
                        label: 'Avg Speed/Question',
                        value: '${result.avgSecondsPerQuestion.toStringAsFixed(1)}s',
                        icon: Icons.speed_rounded,
                        color: const Color(0xFF2563EB),
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Review Mistakes Section
                if (result.mistakes.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Review Mistakes (${result.mistakes.length})',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.sp, color: textThemeColor),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  ...result.mistakes.map(
                    (m) => Container(
                      margin: EdgeInsets.only(bottom: 8.h),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                      child: ExpansionTile(
                        leading: Icon(Icons.cancel_rounded, color: AppColors.errorRed, size: 22.r),
                        title: Text(
                          m.question.expression,
                          style: AppTheme.numericTextStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp, color: textThemeColor),
                        ),
                        subtitle: Text(
                          'Your Answer: ${m.userAnswer} | Correct: ${m.correctAnswer}',
                          style: TextStyle(color: isDark ? Colors.white70 : AppColors.secondaryText, fontSize: 11.sp),
                        ),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(12.r),
                            child: Text(
                              m.question.explanation,
                              style: TextStyle(color: textThemeColor, fontSize: 12.5.sp),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),
                ],

                // 3D DYNAMIC PRIMARY ACTION BUTTON
                if (isAdventure) ...[
                  if (isPassed && nextLevel != null)
                    // DIRECT MOVE TO NEXT LEVEL BUTTON
                    Neumorphic3DCard(
                      gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                      borderRadius: 20.r,
                      height: 52.h,
                      onTap: () {
                        context.pushReplacement('/gameplay', extra: {
                          'level': nextLevel,
                          'mode': 'adventure',
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24.r),
                          SizedBox(width: 8.w),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'NEXT LEVEL (Level ${nextLevel.levelNumber}) ➔',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                                shadows: const [
                                  Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    // RETRY ADVENTURE LEVEL
                    Neumorphic3DCard(
                      gradientColors: const [Color(0xFFEF4444), Color(0xFFDC2626)],
                      borderRadius: 20.r,
                      height: 52.h,
                      onTap: () {
                        context.pushReplacement('/gameplay', extra: {
                          'level': level,
                          'mode': mode,
                          'topic': topic,
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.refresh_rounded, color: Colors.white, size: 22.r),
                          SizedBox(width: 8.w),
                          Text(
                            'RETRY LEVEL ${level?.levelNumber ?? ''} 🔄',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                ] else ...[
                  // QUICK PRACTICE / GAME / CUSTOM QUIZ -> PLAY AGAIN
                  Neumorphic3DCard(
                    gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    borderRadius: 20.r,
                    height: 52.h,
                    onTap: () {
                      context.pushReplacement('/gameplay', extra: {
                        'level': level,
                        'mode': mode,
                        'topic': topic,
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.replay_rounded, color: Colors.white, size: 22.r),
                        SizedBox(width: 8.w),
                        Text(
                          'PLAY AGAIN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            shadows: const [
                              Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 10.h),

                // SECONDARY ACTION (BACK TO LEVEL MAP / HOME)
                TextButton(
                  onPressed: () => context.go(isAdventure ? '/adventure' : '/home'),
                  child: Text(
                    isAdventure ? 'Back to Level Map' : 'Back to Home',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.sp,
                      color: isDark ? Colors.white70 : AppColors.secondaryText,
                    ),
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

class _ResultStatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _ResultStatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24.r),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTheme.numericTextStyle.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : AppColors.darkNavy,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white60 : AppColors.secondaryText,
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
