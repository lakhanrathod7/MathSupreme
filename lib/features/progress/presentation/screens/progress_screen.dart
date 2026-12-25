import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Progress Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            tooltip: 'Achievements',
            onPressed: () => context.push('/achievements'),
          ),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Banner
                Card(
                  color: AppColors.primaryBlue,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Text(user.avatar, style: const TextStyle(fontSize: 26)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '🔥 ${user.streak} Days Training Streak',
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.emoji_events_rounded, color: AppColors.rewardGold, size: 32),
                          onPressed: () => context.push('/achievements'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Key Metrics Grid
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Questions Answered',
                        value: '${user.totalQuestionsAnswered}',
                        icon: Icons.quiz_outlined,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        label: 'Overall Accuracy',
                        value: '${user.accuracyPercentage.round()}%',
                        icon: Icons.verified_outlined,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Avg Speed',
                        value: '${user.avgTimePerQuestion.toStringAsFixed(1)}s',
                        icon: Icons.speed_rounded,
                        color: AppColors.accentPurple,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        label: 'Daily Streak',
                        value: '🔥 ${user.streak}d',
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.rewardGold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Weekly Activity Bar Chart
                Text(
                  'Weekly Training Activity',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Questions Answered', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(
                              'This Week',
                              style: AppTheme.numericTextStyle.copyWith(fontSize: 12, color: AppColors.secondaryText),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 160,
                          child: BarChart(
                            BarChartData(
                              borderData: FlBorderData(show: false),
                              gridData: const FlGridData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (val, meta) {
                                      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                      if (val.toInt() >= 0 && val.toInt() < days.length) {
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(
                                            days[val.toInt()],
                                            style: AppTheme.numericTextStyle.copyWith(
                                              fontSize: 11,
                                              color: AppColors.secondaryText,
                                            ),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
                                ),
                              ),
                              barGroups: [
                                BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 10, color: AppColors.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                                BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 15, color: AppColors.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                                BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 25, color: AppColors.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                                BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 18, color: AppColors.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                                BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 30, color: AppColors.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                                BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 22, color: AppColors.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                                BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 12, color: AppColors.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Topic-wise Performance Bars
                Text(
                  'Topic Performance',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _TopicProgressBar(topic: 'Addition', accuracy: 0.85, color: AppColors.successGreen),
                _TopicProgressBar(topic: 'Subtraction', accuracy: 0.78, color: AppColors.primaryBlue),
                _TopicProgressBar(topic: 'Multiplication', accuracy: 0.90, color: AppColors.accentPurple),
                _TopicProgressBar(topic: 'Division', accuracy: 0.65, color: AppColors.rewardGold),
                _TopicProgressBar(topic: 'Percentage', accuracy: 0.60, color: AppColors.errorRed),
                const SizedBox(height: 20),

                // Weak Topics Practice Banner
                Card(
                  color: AppColors.errorRed.withOpacity(0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.errorRed, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Weak Topic: Percentage & Division',
                                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.errorRed),
                              ),
                              Text(
                                'Your accuracy is 60%. Tap to run a focused practice session.',
                                style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            context.push('/gameplay', extra: {'topic': 'Percentage', 'mode': 'practice'});
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.errorRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Practice'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Achievements Gallery Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.emoji_events_rounded, color: AppColors.rewardGold),
                    label: const Text('View All Achievements & Badges'),
                    onPressed: () => context.push('/achievements'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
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
                    style: const TextStyle(fontSize: 10, color: AppColors.secondaryText),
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

class _TopicProgressBar extends StatelessWidget {
  final String topic;
  final double accuracy;
  final Color color;

  const _TopicProgressBar({
    required this.topic,
    required this.accuracy,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(topic, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text(
                '${(accuracy * 100).toInt()}%',
                style: AppTheme.numericTextStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 12, color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: accuracy,
              minHeight: 6,
              backgroundColor: AppColors.lightBorder,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
