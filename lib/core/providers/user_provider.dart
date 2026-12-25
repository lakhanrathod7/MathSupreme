import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local_storage/local_storage_service.dart';
import '../models/user_profile.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('localStorageServiceProvider must be initialized in main()');
});

class UserNotifier extends StateNotifier<UserProfile> {
  final LocalStorageService _storage;

  UserNotifier(this._storage) : super(_storage.loadUserProfile());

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
    final currentCompleted = List<String>.from(state.completedLevelIds);
    if (!currentCompleted.contains(levelId)) {
      currentCompleted.add(levelId);
    }
    state = state.copyWith(
      completedLevelIds: currentCompleted,
    );
    await _storage.saveUserProfile(state);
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
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserProfile>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  return UserNotifier(storage);
});
