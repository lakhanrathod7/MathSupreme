import '../models/adventure_level.dart';
import '../models/math_skill_type.dart';
import '../models/rank_system.dart';

class AdventureData {
  AdventureData._();

  static AdventureLevel getLevel(int levelNum) {
    final isMilestone = RankSystem.rankMilestoneLevels.contains(levelNum);
    final isBoss = levelNum % 10 == 0;
    final isReward = levelNum % 5 == 0 && !isBoss;

    String diff = 'Easy';
    if (levelNum > 680) {
      diff = 'Expert';
    } else if (levelNum > 260) {
      diff = 'Hard';
    } else if (levelNum > 50) {
      diff = 'Medium';
    }

    final pool = MathSkillType.values
        .where((s) => levelNum >= s.unlockLevelRequirement)
        .toList();
    if (pool.isEmpty) pool.add(MathSkillType.additionSubtraction);

    String title = isMilestone
        ? '🏆 Rank Milestone Level $levelNum'
        : (isBoss
            ? '🐉 Boss Level $levelNum'
            : (isReward ? '🎁 Bonus Stage $levelNum' : 'Level $levelNum'));

    return AdventureLevel(
      id: 'adv_lvl_$levelNum',
      levelNumber: levelNum,
      title: title,
      topic: 'Mixed Maths',
      difficulty: diff,
      questionCount: isBoss ? 15 : (isReward ? 5 : 10),
      timeLimitSeconds: isBoss ? 75 : 60,
      passingAccuracy: isBoss ? 80.0 : 70.0,
      type: isBoss ? LevelType.boss : (isReward ? LevelType.reward : LevelType.normal),
      isUnlocked: levelNum == 1,
      skillsPool: pool,
    );
  }
}
