import 'math_question.dart';

class MistakeRecord {
  final MathQuestion question;
  final String userAnswer;
  final String correctAnswer;

  const MistakeRecord({
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
  });
}

class QuizResult {
  final int totalQuestions;
  final int correctCount;
  final int timeTakenSeconds;
  final List<MistakeRecord> mistakes;

  const QuizResult({
    required this.totalQuestions,
    required this.correctCount,
    required this.timeTakenSeconds,
    required this.mistakes,
  });

  int get wrongCount => totalQuestions - correctCount;
  int get attemptedCount => correctCount + mistakes.length;
  double get accuracyPercentage => totalQuestions == 0 ? 0 : (correctCount / totalQuestions) * 100;
  double get avgSecondsPerQuestion => attemptedCount == 0 ? 0 : timeTakenSeconds / attemptedCount;
}
