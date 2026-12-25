import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class RivalItem {
  final int rank;
  final String name;
  final String avatar;
  final int points;
  final String league;
  final bool isUser;

  const RivalItem({
    required this.rank,
    required this.name,
    required this.avatar,
    required this.points,
    required this.league,
    this.isUser = false,
  });
}

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);

    final List<RivalItem> rivals = [
      const RivalItem(rank: 1, name: 'Lightning Leo', avatar: '⚡', points: 420, league: 'Gold'),
      const RivalItem(rank: 2, name: 'Math Genius Maya', avatar: '🧠', points: 380, league: 'Gold'),
      RivalItem(rank: 3, name: user.name, avatar: user.avatar, points: (user.totalQuestionsAnswered * 10) + 250, league: 'Gold', isUser: true),
      const RivalItem(rank: 4, name: 'Quick Calculations Sam', avatar: '🚀', points: 310, league: 'Gold'),
      const RivalItem(rank: 5, name: 'Number Ninja Kai', avatar: '🎯', points: 280, league: 'Gold'),
      const RivalItem(rank: 6, name: 'Prodigy Paige', avatar: '👑', points: 240, league: 'Gold'),
      const RivalItem(rank: 7, name: 'Speedy Sophia', avatar: '🏆', points: 190, league: 'Gold'),
      const RivalItem(rank: 8, name: 'Turbo Tyler', avatar: '🔥', points: 150, league: 'Gold'),
      const RivalItem(rank: 9, name: 'Calcu-Master Chris', avatar: '💎', points: 110, league: 'Gold'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rivals Leaderboard'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // League Banner
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 36),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Gold League Division',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Top 3 promote to Diamond League at week end!',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Competitors List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: rivals.length,
                  itemBuilder: (context, index) {
                    final item = rivals[index];
                    final isTop3 = item.rank <= 3;

                    return Card(
                      color: item.isUser ? AppColors.primaryBlue.withOpacity(0.12) : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: item.isUser
                              ? AppColors.primaryBlue
                              : (isTop3 ? AppColors.successGreen.withOpacity(0.4) : AppColors.lightBorder),
                          width: item.isUser ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isTop3 ? AppColors.rewardGold.withOpacity(0.2) : Colors.grey.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '#${item.rank}',
                                style: AppTheme.numericTextStyle.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isTop3 ? AppColors.rewardGold : AppColors.secondaryText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.primaryBlue.withOpacity(0.12),
                              child: Text(item.avatar, style: const TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name + (item.isUser ? ' (You)' : ''),
                                    style: TextStyle(
                                      fontWeight: item.isUser ? FontWeight.bold : FontWeight.w600,
                                      color: item.isUser ? AppColors.primaryBlue : null,
                                    ),
                                  ),
                                  if (isTop3)
                                    const Text('Promotion Zone 🟢', style: TextStyle(fontSize: 10, color: AppColors.successGreen)),
                                ],
                              ),
                            ),
                            Text(
                              '${item.points} pts',
                              style: AppTheme.numericTextStyle.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
