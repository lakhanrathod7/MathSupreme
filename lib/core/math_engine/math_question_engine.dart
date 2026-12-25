import 'dart:math';
import '../models/math_question.dart';

class MathQuestionEngine {
  static final Random _rng = Random();

  /// Generate a list of questions based on topic, difficulty, or table number.
  static List<MathQuestion> generateQuestions({
    required String topic,
    String difficulty = 'Medium',
    int count = 10,
    int? tableNumber,
  }) {
    final List<MathQuestion> questions = [];
    for (int i = 0; i < count; i++) {
      if (tableNumber != null && tableNumber > 0) {
        questions.add(_generateTableSpecificQuestion('q_${DateTime.now().millisecondsSinceEpoch}_$i', tableNumber, i));
      } else {
        questions.add(_generateSingleQuestion(topic, difficulty, i));
      }
    }
    return questions;
  }

  static MathQuestion _generateTableSpecificQuestion(String id, int tableNumber, int index) {
    int multiplier = (index % 10) + 1; // 1 to 10 or random 1..20
    if (index >= 10) multiplier = _rng.nextInt(20) + 1;
    int ans = tableNumber * multiplier;

    final expression = '$tableNumber × $multiplier = ?';
    final explanation = '$tableNumber × $multiplier = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Table of $tableNumber',
      difficulty: 'Medium',
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateSingleQuestion(String topic, String difficulty, int index) {
    final id = 'q_${DateTime.now().millisecondsSinceEpoch}_$index';
    final topicLower = topic.toLowerCase();

    if (topicLower.contains('addition')) {
      return _generateAddition(id, difficulty);
    } else if (topicLower.contains('subtraction')) {
      return _generateSubtraction(id, difficulty);
    } else if (topicLower.contains('multiplication')) {
      return _generateMultiplication(id, difficulty);
    } else if (topicLower.contains('division')) {
      return _generateDivision(id, difficulty);
    } else if (topicLower.contains('percentage')) {
      return _generatePercentage(id, difficulty);
    } else if (topicLower.contains('square') || topicLower.contains('root')) {
      return _rng.nextBool() ? _generateSquares(id, difficulty) : _generateSquareRoot(id, difficulty);
    } else if (topicLower.contains('true')) {
      return _generateTrueFalse(id, difficulty);
    } else if (topicLower.contains('missing')) {
      return _generateMissingNumber(id, difficulty);
    } else {
      // Mixed arithmetic including Squares and Square Roots
      final randomTopicChoice = _rng.nextInt(7);
      switch (randomTopicChoice) {
        case 0:
          return _generateAddition(id, difficulty);
        case 1:
          return _generateSubtraction(id, difficulty);
        case 2:
          return _generateMultiplication(id, difficulty);
        case 3:
          return _generateDivision(id, difficulty);
        case 4:
          return _generatePercentage(id, difficulty);
        case 5:
          return _generateSquares(id, difficulty);
        default:
          return _generateSquareRoot(id, difficulty);
      }
    }
  }

  static MathQuestion _generateAddition(String id, String difficulty) {
    int maxVal = difficulty == 'Easy' ? 20 : (difficulty == 'Hard' ? 500 : 99);
    int a = _rng.nextInt(maxVal) + 5;
    int b = _rng.nextInt(maxVal) + 5;
    int ans = a + b;

    final expression = '$a + $b = ?';
    final explanation = '$a + $b = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Addition',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateSubtraction(String id, String difficulty) {
    int maxVal = difficulty == 'Easy' ? 30 : (difficulty == 'Hard' ? 400 : 100);
    int a = _rng.nextInt(maxVal) + 15;
    int b = _rng.nextInt(a - 5) + 1;
    int ans = a - b;

    final expression = '$a - $b = ?';
    final explanation = '$a - $b = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Subtraction',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateMultiplication(String id, String difficulty) {
    int a, b;
    if (difficulty == 'Easy') {
      a = _rng.nextInt(9) + 2;
      b = _rng.nextInt(9) + 2;
    } else if (difficulty == 'Hard') {
      a = _rng.nextInt(25) + 11;
      b = _rng.nextInt(15) + 3;
    } else {
      a = _rng.nextInt(12) + 3;
      b = _rng.nextInt(12) + 3;
    }
    int ans = a * b;

    final expression = '$a × $b = ?';
    final explanation = '$a × $b = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Multiplication',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateDivision(String id, String difficulty) {
    int divisor = _rng.nextInt(difficulty == 'Easy' ? 8 : 14) + 2;
    int quotient = _rng.nextInt(difficulty == 'Easy' ? 10 : 20) + 2;
    int dividend = divisor * quotient;

    final expression = '$dividend ÷ $divisor = ?';
    final explanation = '$dividend ÷ $divisor = $quotient because $divisor × $quotient = $dividend.';
    final options = _generateDistractors(quotient);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$quotient',
      options: options,
      explanation: explanation,
      topic: 'Division',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generatePercentage(String id, String difficulty) {
    final percentages = [10, 20, 25, 50, 75];
    int pct = percentages[_rng.nextInt(percentages.length)];
    int base = (_rng.nextInt(20) + 1) * 20;
    int ans = ((pct * base) / 100).round();

    final expression = '$pct% of $base = ?';
    final explanation = '$pct% of $base = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Percentage',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateSquares(String id, String difficulty) {
    int base = _rng.nextInt(difficulty == 'Hard' ? 30 : 15) + 5;
    int ans = base * base;

    final expression = '$base² = ?';
    final explanation = '$base² = $base × $base = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Squares',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateSquareRoot(String id, String difficulty) {
    int base = _rng.nextInt(difficulty == 'Hard' ? 25 : 15) + 3;
    int square = base * base;

    final expression = '√$square = ?';
    final explanation = '√$square = $base because $base × $base = $square.';
    final options = _generateDistractors(base);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$base',
      options: options,
      explanation: explanation,
      topic: 'Square Roots',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateMissingNumber(String id, String difficulty) {
    int a = _rng.nextInt(20) + 5;
    int b = _rng.nextInt(20) + 5;
    int c = a + b;

    final isAMissing = _rng.nextBool();
    final expression = isAMissing ? '? + $b = $c' : '$a + ? = $c';
    final ans = isAMissing ? a : b;

    final explanation = 'Missing number is $ans because $c - ${(isAMissing ? b : a)} = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Missing Number',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateTrueFalse(String id, String difficulty) {
    int a = _rng.nextInt(12) + 2;
    int b = _rng.nextInt(12) + 2;
    int correctAns = a * b;
    bool isTrue = _rng.nextBool();
    int displayedAns = isTrue ? correctAns : correctAns + (_rng.nextBool() ? 2 : -2);

    final expression = '$a × $b = $displayedAns';
    final explanation = '$a × $b = $correctAns, so statement is ${isTrue ? "True" : "False"}.';

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: isTrue ? 'True' : 'False',
      options: ['True', 'False'],
      explanation: explanation,
      topic: 'True/False',
      difficulty: difficulty,
      inputType: QuestionInputType.trueFalse,
    );
  }

  static List<String> _generateDistractors(int correctAns) {
    final Set<int> distractors = {correctAns};

    final candidates = [
      correctAns + 1,
      correctAns - 1,
      correctAns + 2,
      correctAns - 2,
      correctAns + 10,
      correctAns - 10,
      correctAns + 5,
      correctAns - 5,
    ];

    for (var c in candidates) {
      if (c > 0 && c != correctAns) {
        distractors.add(c);
      }
      if (distractors.length >= 4) break;
    }

    while (distractors.length < 4) {
      int extra = correctAns + _rng.nextInt(15) + 3;
      if (extra > 0) distractors.add(extra);
    }

    final list = distractors.map((e) => '$e').toList();
    list.shuffle(_rng);
    return list;
  }
}
