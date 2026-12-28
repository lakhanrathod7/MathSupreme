
import 'package:flutter/material.dart';

class RankInfo {
  final int rankNumber;
  final String name;
  final String division; // '', 'I', 'II', 'III', etc.
  final int startLevel;
  final int endLevel;
  final int totalLevelsInRank;
  final IconData icon;
  final Color primaryColor;
  final Color badgeColor;

  const RankInfo({
    required this.rankNumber,
    required this.name,
    this.division = '',
    required this.startLevel,
    required this.endLevel,
    required this.totalLevelsInRank,
    required this.icon,
    required this.primaryColor,
    required this.badgeColor,
  });

  String get fullRankTitle => division.isEmpty ? name : '$name $division';
}

class RankSystem {
  static const List<int> rankMilestoneLevels = [
    50,   // Rookie -> Beginner
    110,  // Beginner -> Contender
    180,  // Contender -> Challenger
    260,  // Challenger -> Specialist
    350,  // Specialist -> Expert
    450,  // Expert -> Master
    560,  // Master -> Elite Master
    680,  // Elite Master -> Grandmaster
    810,  // Grandmaster -> Supreme Grandmaster
    950,  // Supreme Grandmaster -> MathSupreme
    1100, // MathSupreme -> MathSupreme I
  ];

  static RankInfo getRankForLevel(int levelNumber) {
    if (levelNumber <= 50) {
      return const RankInfo(
        rankNumber: 1,
        name: 'Rookie',
        startLevel: 1,
        endLevel: 50,
        totalLevelsInRank: 50,
        icon: Icons.shield_outlined,
        primaryColor: Colors.deepPurple,
        badgeColor: Colors.deepPurpleAccent,
      );
    } else if (levelNumber <= 110) {
      return const RankInfo(
        rankNumber: 2,
        name: 'Beginner',
        startLevel: 51,
        endLevel: 110,
        totalLevelsInRank: 60,
        icon: Icons.military_tech_rounded,
        primaryColor: Color(0xFF10B981),
        badgeColor: Color(0xFF34D399),
      );
    } else if (levelNumber <= 180) {
      return const RankInfo(
        rankNumber: 3,
        name: 'Contender',
        startLevel: 111,
        endLevel: 180,
        totalLevelsInRank: 70,
        icon: Icons.sports_score_rounded,
        primaryColor: Color(0xFF0284C7),
        badgeColor: Color(0xFF38BDF8),
      );
    } else if (levelNumber <= 260) {
      return const RankInfo(
        rankNumber: 4,
        name: 'Challenger',
        startLevel: 181,
        endLevel: 260,
        totalLevelsInRank: 80,
        icon: Icons.bolt_rounded,
        primaryColor: Color(0xFF2563EB),
        badgeColor: Color(0xFF60A5FA),
      );
    } else if (levelNumber <= 350) {
      return const RankInfo(
        rankNumber: 5,
        name: 'Specialist',
        startLevel: 261,
        endLevel: 350,
        totalLevelsInRank: 90,
        icon: Icons.psychology_rounded,
        primaryColor: Color(0xFF8B5CF6),
        badgeColor: Color(0xFFA78BFA),
      );
    } else if (levelNumber <= 450) {
      return const RankInfo(
        rankNumber: 6,
        name: 'Expert',
        startLevel: 351,
        endLevel: 450,
        totalLevelsInRank: 100,
        icon: Icons.verified_rounded,
        primaryColor: Color(0xFFD97706),
        badgeColor: Color(0xFFFBBF24),
      );
    } else if (levelNumber <= 560) {
      return const RankInfo(
        rankNumber: 7,
        name: 'Master',
        startLevel: 451,
        endLevel: 560,
        totalLevelsInRank: 110,
        icon: Icons.star_rounded,
        primaryColor: Color(0xFFEA580C),
        badgeColor: Color(0xFFFB923C),
      );
    } else if (levelNumber <= 680) {
      return const RankInfo(
        rankNumber: 8,
        name: 'Elite Master',
        startLevel: 561,
        endLevel: 680,
        totalLevelsInRank: 120,
        icon: Icons.workspace_premium_rounded,
        primaryColor: Color(0xFFDC2626),
        badgeColor: Color(0xFFF87171),
      );
    } else if (levelNumber <= 810) {
      return const RankInfo(
        rankNumber: 9,
        name: 'Grandmaster',
        startLevel: 681,
        endLevel: 810,
        totalLevelsInRank: 130,
        icon: Icons.auto_awesome_rounded,
        primaryColor: Color(0xFFBE123C),
        badgeColor: Color(0xFFFB7185),
      );
    } else if (levelNumber <= 950) {
      return const RankInfo(
        rankNumber: 10,
        name: 'Supreme Grandmaster',
        startLevel: 811,
        endLevel: 950,
        totalLevelsInRank: 140,
        icon: Icons.diamond_rounded,
        primaryColor: Color(0xFF9333EA),
        badgeColor: Color(0xFFC084FC),
      );
    } else if (levelNumber <= 1100) {
      return const RankInfo(
        rankNumber: 11,
        name: 'MathSupreme',
        startLevel: 951,
        endLevel: 1100,
        totalLevelsInRank: 150,
        icon: Icons.emoji_events_rounded,
        primaryColor: Color(0xFF4F46E5),
        badgeColor: Color(0xFF818CF8),
      );
    } else {
      // Infinite Division after Level 1100 (MathSupreme I, MathSupreme II, etc.)
      final extraLevels = levelNumber - 1100 - 1;
      final divIndex = (extraLevels ~/ 150) + 1;
      final start = 1100 + (divIndex - 1) * 150 + 1;
      final end = start + 149;
      final romanDiv = _toRoman(divIndex);

      return RankInfo(
        rankNumber: 11 + divIndex,
        name: 'MathSupreme',
        division: romanDiv,
        startLevel: start,
        endLevel: end,
        totalLevelsInRank: 150,
        icon: Icons.emoji_events_rounded,
        primaryColor: const Color(0xFF4F46E5),
        badgeColor: const Color(0xFF818CF8),
      );
    }
  }

  static String _toRoman(int number) {
    const map = {
      1000: 'M', 900: 'CM', 500: 'D', 400: 'CD',
      100: 'C', 90: 'XC', 50: 'L', 40: 'XL',
      10: 'X', 9: 'IX', 5: 'V', 4: 'IV', 1: 'I'
    };
    var result = '';
    var n = number;
    for (var entry in map.entries) {
      while (n >= entry.key) {
        result += entry.value;
        n -= entry.key;
      }
    }
    return result;
  }
}
