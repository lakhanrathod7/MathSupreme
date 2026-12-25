class UserProfile {
  final String name;
  final String avatar;
  final int streak;
  final int totalQuestionsAnswered;
  final int correctAnswersCount;
  final double avgTimePerQuestion;
  final String lastActiveDate;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool isDarkMode;
  final List<String> completedLevelIds;
  final List<String> unlockedAchievementIds;

  const UserProfile({
    this.name = 'Math Prodigy',
    this.avatar = '⚡',
    this.streak = 1,
    this.totalQuestionsAnswered = 0,
    this.correctAnswersCount = 0,
    this.avgTimePerQuestion = 0.0,
    this.lastActiveDate = '',
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.isDarkMode = false,
    this.completedLevelIds = const [],
    this.unlockedAchievementIds = const [],
  });

  double get accuracyPercentage {
    if (totalQuestionsAnswered == 0) return 0.0;
    return (correctAnswersCount / totalQuestionsAnswered) * 100;
  }

  UserProfile copyWith({
    String? name,
    String? avatar,
    int? streak,
    int? totalQuestionsAnswered,
    int? correctAnswersCount,
    double? avgTimePerQuestion,
    String? lastActiveDate,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? isDarkMode,
    List<String>? completedLevelIds,
    List<String>? unlockedAchievementIds,
  }) {
    return UserProfile(
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      streak: streak ?? this.streak,
      totalQuestionsAnswered: totalQuestionsAnswered ?? this.totalQuestionsAnswered,
      correctAnswersCount: correctAnswersCount ?? this.correctAnswersCount,
      avgTimePerQuestion: avgTimePerQuestion ?? this.avgTimePerQuestion,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      completedLevelIds: completedLevelIds ?? this.completedLevelIds,
      unlockedAchievementIds: unlockedAchievementIds ?? this.unlockedAchievementIds,
    );
  }
}
