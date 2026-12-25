import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/achievements_data.dart';
import '../../../../core/providers/user_provider.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements & Badges'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: AchievementsData.achievements.length,
          itemBuilder: (context, index) {
            final ach = AchievementsData.achievements[index];
            final isUnlocked = user.unlockedAchievementIds.contains(ach.id) ||
                (ach.id == 'ach_first_win' && user.totalQuestionsAnswered > 0) ||
                (ach.id == 'ach_100_questions' && user.totalQuestionsAnswered >= 100) ||
                (ach.id == 'ach_math_champion' && user.totalQuestionsAnswered >= 30);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: isUnlocked
                          ? AppColors.rewardGold.withOpacity(0.15)
                          : Colors.grey.withOpacity(0.12),
                      child: Icon(
                        ach.icon,
                        color: isUnlocked ? AppColors.rewardGold : Colors.grey,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                ach.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isUnlocked ? null : AppColors.secondaryText,
                                    ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isUnlocked
                                      ? AppColors.successGreen.withOpacity(0.15)
                                      : Colors.grey.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isUnlocked ? 'UNLOCKED' : 'LOCKED',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: isUnlocked ? AppColors.successGreen : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ach.description,
                            style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
