enum LevelType { normal, reward, boss }

class AdventureLevel {
  final String id;
  final String worldId;
  final int levelNumber;
  final String title;
  final String topic;
  final String difficulty;
  final int questionCount;
  final int timeLimitSeconds;
  final double passingAccuracy; // e.g. 70.0 for 70%
  final LevelType type;
  final bool isUnlocked;
  final int highScore;

  const AdventureLevel({
    required this.id,
    required this.worldId,
    required this.levelNumber,
    required this.title,
    required this.topic,
    this.difficulty = 'Medium',
    this.questionCount = 10,
    this.timeLimitSeconds = 60,
    this.passingAccuracy = 70.0,
    this.type = LevelType.normal,
    this.isUnlocked = false,
    this.highScore = 0,
  });

  AdventureLevel copyWith({
    bool? isUnlocked,
    int? highScore,
  }) {
    return AdventureLevel(
      id: id,
      worldId: worldId,
      levelNumber: levelNumber,
      title: title,
      topic: topic,
      difficulty: difficulty,
      questionCount: questionCount,
      timeLimitSeconds: timeLimitSeconds,
      passingAccuracy: passingAccuracy,
      type: type,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      highScore: highScore ?? this.highScore,
    );
  }
}
