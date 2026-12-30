import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local_storage/local_storage_service.dart';
import '../models/math_skill_type.dart';
import '../models/skill_performance.dart';
import '../models/user_profile.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('localStorageServiceProvider must be initialized in main()');
});

class UserNotifier extends StateNotifier<UserProfile> {
  final LocalStorageService _storage;

  UserNotifier(this._storage) : super(_storage.loadUserProfile()) {
    checkAndRefreshStreakOnLaunch();
  }

  /// Automatically check streak state on app startup:
  /// - If user opened today: streak stays current.
  /// - If last active was yesterday: streak preserved.
  /// - If last active was >1 day ago: streak resets to 0.
  void checkAndRefreshStreakOnLaunch() {
    if (state.lastActiveDate.isEmpty) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    try {
      final parts = state.lastActiveDate.split('-');
      if (parts.length == 3) {
        final lastDate = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        final differenceInDays = today.difference(lastDate).inDays;

        if (differenceInDays > 1) {
          // Missed 1 or more consecutive days -> reset streak to 0
          state = state.copyWith(streak: 0);
          _storage.saveUserProfile(state);
        }
      }
    } catch (_) {}
  }

  /// Record daily activity and increment streak when completing practice or level:
  Future<void> updateStreakAndActivity() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (state.lastActiveDate == todayStr) {
      return; // Streak already updated for today
    }

    int newStreak = state.streak;

    if (state.lastActiveDate.isNotEmpty) {
      try {
        final parts = state.lastActiveDate.split('-');
        if (parts.length == 3) {
          final lastDate = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
          final diffDays = today.difference(lastDate).inDays;

          if (diffDays == 1) {
            newStreak += 1; // Successive day streak!
          } else if (diffDays > 1) {
            newStreak = 1; // Missed a day -> reset to 1
          } else {
            newStreak = 1;
          }
        }
      } catch (_) {
        newStreak = 1;
      }
    } else {
      newStreak = 1;
    }

    state = state.copyWith(
      streak: newStreak,
      lastActiveDate: todayStr,
    );
    await _storage.saveUserProfile(state);
  }

  Future<void> updateProfile({
    String? name,
    String? avatar,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? isDarkMode,
  }) async {
    state = state.copyWith(
      name: name,
      avatar: avatar,
      soundEnabled: soundEnabled,
      hapticsEnabled: hapticsEnabled,
      isDarkMode: isDarkMode,
    );
    await _storage.saveUserProfile(state);
  }

  Future<void> toggleDarkMode() async {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    await _storage.saveUserProfile(state);
  }

  Future<void> completeLevel(String levelId) async {
    await completeLevelWithStars(levelId, 1);
  }

  Future<void> completeLevelWithStars(
    String levelId,
    int starsEarned,
  ) async {
    final currentCompleted = List<String>.from(state.completedLevelIds);
    if (!currentCompleted.contains(levelId)) {
      currentCompleted.add(levelId);
    }

    final updatedStars = Map<String, int>.from(state.levelStarsMap);
    final previousStars = updatedStars[levelId] ?? 0;
    if (starsEarned > previousStars) {
      updatedStars[levelId] = starsEarned;
    }

    state = state.copyWith(
      completedLevelIds: currentCompleted,
      levelStarsMap: updatedStars,
    );
    await _storage.saveUserProfile(state);
    await updateStreakAndActivity();
  }

  Future<void> recordSkillAttempt(
    MathSkillType skill,
    bool isCorrect,
    double timeSeconds, {
    String? mistakeDetail,
  }) async {
    final perfs = Map<MathSkillType, SkillPerformance>.from(state.skillPerformances);
    final currentPerf = perfs[skill] ?? SkillPerformance(skill: skill);

    final updatedAttempts = currentPerf.totalAttempts + 1;
    final updatedCorrect = currentPerf.correctCount + (isCorrect ? 1 : 0);
    final updatedTime = currentPerf.totalTimeSeconds + timeSeconds;
    final mistakes = List<String>.from(currentPerf.recentMistakes);
    if (!isCorrect && mistakeDetail != null) {
      mistakes.add(mistakeDetail);
      if (mistakes.length > 10) mistakes.removeAt(0);
    }

    perfs[skill] = currentPerf.copyWith(
      totalAttempts: updatedAttempts,
      correctCount: updatedCorrect,
      totalTimeSeconds: updatedTime,
      recentMistakes: mistakes,
    );

    state = state.copyWith(skillPerformances: perfs);
    await _storage.saveUserProfile(state);
    await updateStreakAndActivity();
  }

  Future<void> recordQuizSession({
    required int questionsCount,
    required int correctCount,
    required double totalTimeSeconds,
  }) async {
    final totalQ = state.totalQuestionsAnswered + questionsCount;
    final correctQ = state.correctAnswersCount + correctCount;
    final currentTotalSec = state.avgTimePerQuestion * state.totalQuestionsAnswered;
    final newAvg = totalQ == 0 ? 0.0 : (currentTotalSec + totalTimeSeconds) / totalQ;

    state = state.copyWith(
      totalQuestionsAnswered: totalQ,
      correctAnswersCount: correctQ,
      avgTimePerQuestion: newAvg,
    );
    await _storage.saveUserProfile(state);
    await updateStreakAndActivity();
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserProfile>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  return UserNotifier(storage);
});
