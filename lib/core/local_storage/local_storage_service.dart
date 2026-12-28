import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/math_skill_type.dart';
import '../models/skill_performance.dart';
import '../models/user_profile.dart';

class LocalStorageService {
  static const String _keyName = 'user_name';
  static const String _keyAvatar = 'user_avatar';
  static const String _keyStreak = 'user_streak';
  static const String _keyTotalQuestions = 'total_questions';
  static const String _keyCorrectAnswers = 'correct_answers';
  static const String _keyAvgTime = 'avg_time_sec';
  static const String _keyLastActiveDate = 'last_active_date';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyHapticsEnabled = 'haptics_enabled';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyCompletedLevels = 'completed_levels';
  static const String _keyLevelStarsMap = 'level_stars_json';
  static const String _keyUnlockedAchievements = 'unlocked_achievements';
  static const String _keySkillPerfMap = 'skill_perf_json';

  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  UserProfile loadUserProfile() {
    final name = _prefs.getString(_keyName) ?? 'Math Prodigy';
    final avatar = _prefs.getString(_keyAvatar) ?? '⚡';
    final streak = _prefs.getInt(_keyStreak) ?? 1;
    final totalQuestions = _prefs.getInt(_keyTotalQuestions) ?? 0;
    final correctAnswers = _prefs.getInt(_keyCorrectAnswers) ?? 0;
    final avgTime = _prefs.getDouble(_keyAvgTime) ?? 0.0;
    final lastActiveDate = _prefs.getString(_keyLastActiveDate) ?? '';
    final soundEnabled = _prefs.getBool(_keySoundEnabled) ?? true;
    final hapticsEnabled = _prefs.getBool(_keyHapticsEnabled) ?? true;
    final isDarkMode = _prefs.getBool(_keyDarkMode) ?? false;
    final completedLevels = _prefs.getStringList(_keyCompletedLevels) ?? [];
    final unlockedAchievements = _prefs.getStringList(_keyUnlockedAchievements) ?? [];

    // Parse Level Stars Map
    final starsJsonStr = _prefs.getString(_keyLevelStarsMap) ?? '{}';
    final Map<String, int> levelStarsMap = {};
    try {
      final decoded = json.decode(starsJsonStr) as Map<String, dynamic>;
      decoded.forEach((k, v) {
        levelStarsMap[k] = (v as num).toInt();
      });
    } catch (_) {}

    // Parse Skill Performance Map
    final perfJsonStr = _prefs.getString(_keySkillPerfMap) ?? '{}';
    final Map<MathSkillType, SkillPerformance> skillPerformances = {};
    try {
      final decoded = json.decode(perfJsonStr) as Map<String, dynamic>;
      decoded.forEach((k, v) {
        final skill = MathSkillType.values.firstWhere(
          (s) => s.name == k,
          orElse: () => MathSkillType.additionSubtraction,
        );
        skillPerformances[skill] = SkillPerformance.fromJson(v as Map<String, dynamic>);
      });
    } catch (_) {}

    return UserProfile(
      name: name,
      avatar: avatar,
      streak: streak,
      totalQuestionsAnswered: totalQuestions,
      correctAnswersCount: correctAnswers,
      avgTimePerQuestion: avgTime,
      lastActiveDate: lastActiveDate,
      soundEnabled: soundEnabled,
      hapticsEnabled: hapticsEnabled,
      isDarkMode: isDarkMode,
      completedLevelIds: completedLevels,
      levelStarsMap: levelStarsMap,
      unlockedAchievementIds: unlockedAchievements,
      skillPerformances: skillPerformances,
    );
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(_keyName, profile.name);
    await _prefs.setString(_keyAvatar, profile.avatar);
    await _prefs.setInt(_keyStreak, profile.streak);
    await _prefs.setInt(_keyTotalQuestions, profile.totalQuestionsAnswered);
    await _prefs.setInt(_keyCorrectAnswers, profile.correctAnswersCount);
    await _prefs.setDouble(_keyAvgTime, profile.avgTimePerQuestion);
    await _prefs.setString(_keyLastActiveDate, profile.lastActiveDate);
    await _prefs.setBool(_keySoundEnabled, profile.soundEnabled);
    await _prefs.setBool(_keyHapticsEnabled, profile.hapticsEnabled);
    await _prefs.setBool(_keyDarkMode, profile.isDarkMode);
    await _prefs.setStringList(_keyCompletedLevels, profile.completedLevelIds);
    await _prefs.setStringList(_keyUnlockedAchievements, profile.unlockedAchievementIds);

    // Encode Stars Map
    final starsJsonStr = json.encode(profile.levelStarsMap);
    await _prefs.setString(_keyLevelStarsMap, starsJsonStr);

    // Encode Skill Performance Map
    final Map<String, dynamic> perfMapJson = {};
    profile.skillPerformances.forEach((k, v) {
      perfMapJson[k.name] = v.toJson();
    });
    await _prefs.setString(_keySkillPerfMap, json.encode(perfMapJson));
  }

  int getGameHighScore(String gameId) {
    return _prefs.getInt('game_high_score_$gameId') ?? 0;
  }

  Future<void> setGameHighScore(String gameId, int score) async {
    final currentHigh = getGameHighScore(gameId);
    if (score > currentHigh) {
      await _prefs.setInt('game_high_score_$gameId', score);
    }
  }

  static const String _keyTrickProgressMap = 'trick_progress_json';

  Map<String, dynamic> loadTrickProgressMapRaw() {
    final jsonStr = _prefs.getString(_keyTrickProgressMap) ?? '{}';
    try {
      return json.decode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveTrickProgressRaw(String trickId, Map<String, dynamic> progressJson) async {
    final map = loadTrickProgressMapRaw();
    map[trickId] = progressJson;
    await _prefs.setString(_keyTrickProgressMap, json.encode(map));
  }
}
