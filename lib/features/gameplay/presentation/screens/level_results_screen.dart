import 'package:flutter/material.dart';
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
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Rank Promotion Banner
                if (wasPromoted && newRank != null) ...[
                  Neumorphic3DCard(
                    gradientColors: [newRank!.primaryColor, newRank!.badgeColor],
                    borderRadius: 24,
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text('🏆 RANK PROMOTION! 🏆', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                        const SizedBox(height: 8),
                        Icon(newRank!.icon, size: 54, color: Colors.white),
                        const SizedBox(height: 8),
                        Text(
                          'PROMOTED TO ${newRank!.fullRankTitle.toUpperCase()}!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Next Rank Goal: Reach Level ${newRank!.endLevel + 1}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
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
                  borderRadius: 26,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // 3 Star Display
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final isEarned = index < stars;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Icon(
                              isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 46,
                              color: isEarned ? const Color(0xFFFBBF24) : Colors.white38,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isPassed ? 'STAGE PASSED 🎉' : 'REQUIRES 70% ACCURACY TO PASS 💪',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Accuracy Percentage
                      Text(
                        '${result.accuracyPercentage.round()}%',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: const [
                            Shadow(color: Colors.black38, offset: Offset(0, 3), blurRadius: 6),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Accuracy Target: 70%',
                        style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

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
                    const SizedBox(width: 12),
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
                const SizedBox(height: 22),

                // Review Mistakes Section
                if (result.mistakes.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Review Mistakes (${result.mistakes.length})',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: textThemeColor),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...result.mistakes.map(
                    (m) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                      child: ExpansionTile(
                        leading: const Icon(Icons.cancel_rounded, color: AppColors.errorRed),
                        title: Text(
                          m.question.expression,
                          style: AppTheme.numericTextStyle.copyWith(fontWeight: FontWeight.bold, color: textThemeColor),
                        ),
                        subtitle: Text(
                          'Your Answer: ${m.userAnswer} | Correct: ${m.correctAnswer}',
                          style: TextStyle(color: isDark ? Colors.white70 : AppColors.secondaryText, fontSize: 11.5),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Text(
                              m.question.explanation,
                              style: TextStyle(color: textThemeColor, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 3D DYNAMIC PRIMARY ACTION BUTTON
                if (isAdventure) ...[
                  if (isPassed && nextLevel != null)
                    // DIRECT MOVE TO NEXT LEVEL BUTTON
                    Neumorphic3DCard(
                      gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                      borderRadius: 20,
                      height: 54,
                      onTap: () {
                        context.pushReplacement('/gameplay', extra: {
                          'level': nextLevel,
                          'mode': 'adventure',
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
                          const SizedBox(width: 8),
                          Text(
                            'NEXT LEVEL (Level ${nextLevel.levelNumber}) ➔',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                              shadows: [
                                Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    // RETRY ADVENTURE LEVEL
                    Neumorphic3DCard(
                      gradientColors: const [Color(0xFFEF4444), Color(0xFFDC2626)],
                      borderRadius: 20,
                      height: 54,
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
                          const Icon(Icons.refresh_rounded, color: Colors.white, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'RETRY LEVEL ${level?.levelNumber ?? ''} 🔄',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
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
                    borderRadius: 20,
                    height: 54,
                    onTap: () {
                      context.pushReplacement('/gameplay', extra: {
                        'level': level,
                        'mode': mode,
                        'topic': topic,
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.replay_rounded, color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'PLAY AGAIN 🔄',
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
                  ),
                ],
                const SizedBox(height: 12),

                // SECONDARY ACTION (BACK TO LEVEL MAP / HOME)
                TextButton(
                  onPressed: () => context.go(isAdventure ? '/adventure' : '/home'),
                  child: Text(
                    isAdventure ? 'Back to Level Map' : 'Back to Home',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTheme.numericTextStyle.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : AppColors.darkNavy,
                  ),
                ),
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
          ),
        ],
      ),
    );
  }
}
