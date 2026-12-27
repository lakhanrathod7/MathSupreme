import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/models/quiz_result.dart';
import '../../../../core/models/rank_system.dart';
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
    final isPassed = result.accuracyPercentage >= 70.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Rank Promotion Banner
              if (wasPromoted && newRank != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [newRank!.primaryColor, newRank!.badgeColor],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: newRank!.primaryColor.withOpacity(0.4),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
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
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],

              // Header Card with 3 Stars
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isPassed ? AppColors.successGreen.withOpacity(0.4) : AppColors.errorRed.withOpacity(0.4),
                  ),
                ),
                child: Column(
                  children: [
                    // 3 Star Display
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final isEarned = index < stars;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
                            size: 42,
                            color: isEarned ? const Color(0xFFFBBF24) : Colors.grey.shade400,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isPassed ? AppColors.successGreen.withOpacity(0.12) : AppColors.errorRed.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPassed ? 'LEVEL COMPLETED 🎉' : 'REQUIRES 70% ACCURACY TO PASS 💪',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: isPassed ? AppColors.successGreen : AppColors.errorRed,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Accuracy Percentage
                    Text(
                      '${result.accuracyPercentage.round()}%',
                      style: AppTheme.numericTextStyle.copyWith(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: isPassed ? AppColors.successGreen : AppColors.errorRed,
                      ),
                    ),
                    const Text('Accuracy Target: 70%', style: TextStyle(color: AppColors.secondaryText)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Metrics Grid
              Row(
                children: [
                  Expanded(
                    child: _ResultStatBox(
                      label: 'Correct',
                      value: '${result.correctCount}/${result.totalQuestions}',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.successGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ResultStatBox(
                      label: 'Avg Speed',
                      value: '${result.avgSecondsPerQuestion.toStringAsFixed(1)}s',
                      icon: Icons.speed_rounded,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Review Mistakes Section
              if (result.mistakes.isNotEmpty) ...[
                Text(
                  'Review Mistakes (${result.mistakes.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...result.mistakes.map(
                  (m) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ExpansionTile(
                      leading: const Icon(Icons.cancel_rounded, color: AppColors.errorRed),
                      title: Text(
                        m.question.expression,
                        style: AppTheme.numericTextStyle.copyWith(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Your Answer: ${m.userAnswer} | Correct: ${m.correctAnswer}'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Text(m.question.explanation),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Actions
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    context.pushReplacement('/gameplay', extra: {
                      'level': level,
                      'mode': mode,
                      'topic': topic,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Retry Level', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.go(mode == 'adventure' ? '/adventure' : '/home'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(mode == 'adventure' ? 'Back to Level Map' : 'Back to Home'),
                ),
              ),
            ],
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

  const _ResultStatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTheme.numericTextStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
