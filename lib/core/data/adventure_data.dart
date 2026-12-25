import '../models/adventure_level.dart';

class AdventureData {
  AdventureData._();

  static final List<AdventureLevel> levels = List.generate(50, (index) {
    final levelNum = index + 1;
    String diff = 'Easy';
    if (levelNum > 35) {
      diff = 'Expert';
    } else if (levelNum > 20) {
      diff = 'Hard';
    } else if (levelNum > 10) {
      diff = 'Medium';
    }

    final isBoss = levelNum % 10 == 0;
    final isReward = levelNum % 5 == 0 && !isBoss;

    String title = isBoss
        ? 'Boss Level $levelNum'
        : (isReward ? 'Bonus Stage $levelNum' : 'Mixed Challenge $levelNum');

    return AdventureLevel(
      id: 'adv_lvl_$levelNum',
      worldId: 'main_world',
      levelNumber: levelNum,
      title: title,
      topic: 'Mixed Maths',
      difficulty: diff,
      questionCount: isBoss ? 15 : (isReward ? 5 : 10),
      timeLimitSeconds: isBoss ? 75 : 60,
      passingAccuracy: isBoss ? 80.0 : 70.0,
      type: isBoss ? LevelType.boss : (isReward ? LevelType.reward : LevelType.normal),
      isUnlocked: levelNum == 1,
    );
  });
}
