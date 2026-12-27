import 'package:flutter/material.dart';
import 'adventure_level.dart';

class AdventureWorld {
  final String id;
  final int worldNumber;
  final String name;
  final String description;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final int startLevel;
  final int endLevel;
  final List<AdventureLevel> levels;

  const AdventureWorld({
    required this.id,
    required this.worldNumber,
    required this.name,
    required this.description,
    required this.icon,
    required this.primaryColor,
    this.secondaryColor = Colors.blueAccent,
    required this.startLevel,
    required this.endLevel,
    required this.levels,
  });

  int get completedLevelsCount => levels.where((l) => l.isUnlocked).length;
  double get progressPercentage => levels.isEmpty ? 0 : completedLevelsCount / levels.length;
}
