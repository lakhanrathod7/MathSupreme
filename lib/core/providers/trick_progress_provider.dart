import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local_storage/local_storage_service.dart';
import '../models/trick_progress.dart';
import 'user_provider.dart';

class TrickProgressNotifier extends StateNotifier<Map<String, TrickProgress>> {
  final LocalStorageService _storage;

  TrickProgressNotifier(this._storage) : super({}) {
    _loadProgress();
  }

  void _loadProgress() {
    final rawMap = _storage.loadTrickProgressMapRaw();
    final Map<String, TrickProgress> map = {};

    rawMap.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        final progress = TrickProgress.fromJson(value);
        map[key] = progress.copyWith(status: progress.computedStatus);
      }
    });

    state = map;
  }

  TrickProgress getProgress(String trickId) {
    return state[trickId] ?? TrickProgress(trickId: trickId);
  }

  Future<void> recordPracticeResult({
    required String trickId,
    required int correctCount,
    required int totalCount,
  }) async {
    final current = getProgress(trickId);

    final newAttempts = current.attempts + 1;
    final newCorrect = current.correctAnswers + correctCount;
    final newTotal = current.totalQuestionsAnswered + totalCount;
    final sessionAcc = totalCount > 0 ? (correctCount / totalCount) * 100.0 : 0.0;

    // Exponential moving average for accuracy percentage
    final newAccuracy = current.attempts == 0
        ? sessionAcc
        : (current.accuracyPercentage * 0.4) + (sessionAcc * 0.6);

    final now = DateTime.now();

    // Spaced repetition interval calculation:
    // Confident (>= 85%): Review in 5 days
    // Practising (>= 60%): Review in 2 days
    // Learning (< 60%): Review tomorrow
    final daysToReview = newAccuracy >= 85.0 ? 5 : (newAccuracy >= 60.0 ? 2 : 1);
    final nextReview = now.add(Duration(days: daysToReview));

    var newStatus = LearningStatus.learning;
    if (newAccuracy >= 85.0 && newAttempts >= 2) {
      newStatus = LearningStatus.confident;
    } else if (newAccuracy >= 60.0) {
      newStatus = LearningStatus.practising;
    }

    final updated = current.copyWith(
      attempts: newAttempts,
      correctAnswers: newCorrect,
      totalQuestionsAnswered: newTotal,
      accuracyPercentage: double.parse(newAccuracy.toStringAsFixed(1)),
      lastPracticeDate: now,
      nextReviewDate: nextReview,
      status: newStatus,
    );

    await _storage.saveTrickProgressRaw(trickId, updated.toJson());

    state = {
      ...state,
      trickId: updated,
    };
  }
}

final trickProgressProvider = StateNotifierProvider<TrickProgressNotifier, Map<String, TrickProgress>>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  return TrickProgressNotifier(storage);
});
