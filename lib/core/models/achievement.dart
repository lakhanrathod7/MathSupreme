import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final int progress;
  final int maxProgress;
  final int rewardCoins;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isUnlocked = false,
    this.progress = 0,
    required this.maxProgress,
    this.rewardCoins = 50,
  });

  Achievement copyWith({
    bool? isUnlocked,
    int? progress,
  }) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      icon: icon,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      progress: progress ?? this.progress,
      maxProgress: maxProgress,
      rewardCoins: rewardCoins,
    );
  }
}
