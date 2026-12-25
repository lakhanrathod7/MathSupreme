import 'package:flutter/material.dart';
import '../models/achievement.dart';

class AchievementsData {
  AchievementsData._();

  static final List<Achievement> achievements = [
    const Achievement(
      id: 'ach_first_win',
      title: 'First Victory',
      description: 'Complete your first math quiz or adventure level.',
      icon: Icons.emoji_events_rounded,
      maxProgress: 1,
      rewardCoins: 30,
    ),
    const Achievement(
      id: 'ach_speed_master',
      title: 'Speed Master',
      description: 'Answer 10 questions in under 30 seconds total.',
      icon: Icons.bolt_rounded,
      maxProgress: 1,
      rewardCoins: 50,
    ),
    const Achievement(
      id: 'ach_mul_master',
      title: 'Multiplication Master',
      description: 'Complete 5 multiplication levels or games.',
      icon: Icons.grid_on_rounded,
      maxProgress: 5,
      rewardCoins: 60,
    ),
    const Achievement(
      id: 'ach_pct_expert',
      title: 'Percentage Expert',
      description: 'Achieve 100% accuracy in Percentage mode.',
      icon: Icons.pie_chart_rounded,
      maxProgress: 1,
      rewardCoins: 50,
    ),
    const Achievement(
      id: 'ach_100_questions',
      title: '100 Questions Completed',
      description: 'Answer 100 math questions across any game mode.',
      icon: Icons.check_circle_rounded,
      maxProgress: 100,
      rewardCoins: 100,
    ),
    const Achievement(
      id: 'ach_7day_streak',
      title: '7-Day Streak',
      description: 'Maintain a daily training streak for 7 consecutive days.',
      icon: Icons.local_fire_department_rounded,
      maxProgress: 7,
      rewardCoins: 150,
    ),
    const Achievement(
      id: 'ach_perfect_score',
      title: 'Perfect Accuracy',
      description: 'Score 100% accuracy in an Adventure Level.',
      icon: Icons.verified_rounded,
      maxProgress: 1,
      rewardCoins: 50,
    ),
    const Achievement(
      id: 'ach_math_champion',
      title: 'Math Champion',
      description: 'Earn 30 total stars in Adventure Mode.',
      icon: Icons.stars_rounded,
      maxProgress: 30,
      rewardCoins: 200,
    ),
  ];
}
