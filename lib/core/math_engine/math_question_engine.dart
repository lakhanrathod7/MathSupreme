import 'dart:math';
import '../models/math_question.dart';
import '../models/math_skill_type.dart';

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
    final Set<String> existingExpressions = {};

    for (int i = 0; i < count; i++) {
      if (tableNumber != null && tableNumber > 0) {
        final q = _generateTableSpecificQuestion('q_${DateTime.now().microsecondsSinceEpoch}_$i', tableNumber, i);
        questions.add(q);
      } else {
        MathQuestion q;
        int attempts = 0;
        do {
          q = _generateSingleQuestion(topic, difficulty, i);
          attempts++;
        } while (existingExpressions.contains(q.expression) && attempts < 30);

        existingExpressions.add(q.expression);
        questions.add(q);
      }
    }
    return questions;
  }

  /// Generate mixed questions for Adventure Mode levels based on unlocked skill pool and adaptive revision weights.
  static List<MathQuestion> generateMixedAdventureQuestions({
    required List<MathSkillType> skillsPool,
    required String difficulty,
    required int count,
    Map<MathSkillType, double>? adaptiveSkillWeights,
  }) {
    final List<MathQuestion> questions = [];
    final Set<String> existingExpressions = {};

    if (skillsPool.isEmpty) {
      skillsPool = [MathSkillType.additionSubtraction];
    }

    final newSkill = skillsPool.last;
    final revisionSkills = skillsPool.length > 1
        ? skillsPool.sublist(0, skillsPool.length - 1)
        : skillsPool;

    // Ratios: 40% New, 40% Revision, 20% Challenge
    final newCount = max(1, (count * 0.40).round());
    final challengeCount = max(1, (count * 0.20).round());
    final revisionCount = count - newCount - challengeCount;

    // 1. New Learning Questions (40%)
    for (int i = 0; i < newCount; i++) {
      MathQuestion q;
      int attempts = 0;
      do {
        q = _generateQuestionForSkill(newSkill, difficulty, 'new_${i}_${_rng.nextInt(100000)}');
        attempts++;
      } while (existingExpressions.contains(q.expression) && attempts < 30);

      existingExpressions.add(q.expression);
      questions.add(q);
    }

    // 2. Revision Questions (40%) using adaptive weights
    for (int i = 0; i < revisionCount; i++) {
      final skill = _selectWeightedSkill(revisionSkills, adaptiveSkillWeights);
      MathQuestion q;
      int attempts = 0;
      do {
        q = _generateQuestionForSkill(skill, difficulty, 'rev_${i}_${_rng.nextInt(100000)}');
        attempts++;
      } while (existingExpressions.contains(q.expression) && attempts < 30);

      existingExpressions.add(q.expression);
      questions.add(q);
    }

    // 3. Challenge & Surprise Questions (20%)
    for (int i = 0; i < challengeCount; i++) {
      final skill = skillsPool[_rng.nextInt(skillsPool.length)];
      MathQuestion q;
      int attempts = 0;
      do {
        q = _generateQuestionForSkill(skill, 'Hard', 'chal_${i}_${_rng.nextInt(100000)}');
        attempts++;
      } while (existingExpressions.contains(q.expression) && attempts < 30);

      existingExpressions.add(q.expression);
      questions.add(q);
    }

    questions.shuffle(_rng);
    return questions;
  }

  static MathSkillType _selectWeightedSkill(
    List<MathSkillType> skills,
    Map<MathSkillType, double>? weights,
  ) {
    if (weights == null || weights.isEmpty) {
      return skills[_rng.nextInt(skills.length)];
    }

    double totalWeight = 0;
    for (var s in skills) {
      totalWeight += weights[s] ?? 1.0;
    }

    double r = _rng.nextDouble() * totalWeight;
    double cumulative = 0;
    for (var s in skills) {
      cumulative += weights[s] ?? 1.0;
      if (r <= cumulative) return s;
    }
    return skills.first;
  }

  static MathQuestion _generateQuestionForSkill(MathSkillType skill, String difficulty, String id) {
    switch (skill) {
      case MathSkillType.additionSubtraction:
        return _rng.nextBool() ? _generateAddition(id, difficulty) : _generateSubtraction(id, difficulty);
      case MathSkillType.multiplicationDivision:
        return _rng.nextBool() ? _generateMultiplication(id, difficulty) : _generateDivision(id, difficulty);
      case MathSkillType.multiplicationTables:
        final tableNum = _rng.nextInt(15) + 2;
        return _generateTableSpecificQuestion(id, tableNum, _rng.nextInt(15));
      case MathSkillType.squares:
        return _generateSquares(id, difficulty);
      case MathSkillType.squareRoots:
        return _generateSquareRoot(id, difficulty);
      case MathSkillType.percentages:
        return _generatePercentage(id, difficulty);
      case MathSkillType.fractionsDecimals:
        return _generateFractionsDecimals(id, difficulty);
      case MathSkillType.missingNumbers:
        return _generateMissingNumber(id, difficulty);
      case MathSkillType.bodmas:
        return _generateBodmas(id, difficulty);
      case MathSkillType.ratiosProportions:
        return _generateRatiosProportions(id, difficulty);
      case MathSkillType.averages:
        return _generateAverages(id, difficulty);
      case MathSkillType.powersExponents:
        return _generatePowersExponents(id, difficulty);
      case MathSkillType.mentalShortcuts:
        return _generateMentalShortcuts(id, difficulty);
    }
  }

  static MathQuestion _generateSingleQuestion(String topic, String difficulty, int index) {
    final id = 'q_${DateTime.now().microsecondsSinceEpoch}_$index';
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
    } else if (topicLower.contains('fraction') || topicLower.contains('decimal')) {
      return _generateFractionsDecimals(id, difficulty);
    } else if (topicLower.contains('bodmas')) {
      return _generateBodmas(id, difficulty);
    } else if (topicLower.contains('ratio')) {
      return _generateRatiosProportions(id, difficulty);
    } else if (topicLower.contains('average')) {
      return _generateAverages(id, difficulty);
    } else if (topicLower.contains('power') || topicLower.contains('exponent')) {
      return _generatePowersExponents(id, difficulty);
    } else if (topicLower.contains('square') || topicLower.contains('root')) {
      return _rng.nextBool() ? _generateSquares(id, difficulty) : _generateSquareRoot(id, difficulty);
    } else if (topicLower.contains('true')) {
      return _generateTrueFalse(id, difficulty);
    } else if (topicLower.contains('missing')) {
      return _generateMissingNumber(id, difficulty);
    } else {
      final randomTopicChoice = _rng.nextInt(12);
      switch (randomTopicChoice) {
        case 0: return _generateAddition(id, difficulty);
        case 1: return _generateSubtraction(id, difficulty);
        case 2: return _generateMultiplication(id, difficulty);
        case 3: return _generateDivision(id, difficulty);
        case 4: return _generatePercentage(id, difficulty);
        case 5: return _generateSquares(id, difficulty);
        case 6: return _generateSquareRoot(id, difficulty);
        case 7: return _generateBodmas(id, difficulty);
        case 8: return _generateFractionsDecimals(id, difficulty);
        case 9: return _generateRatiosProportions(id, difficulty);
        case 10: return _generateAverages(id, difficulty);
        default: return _generatePowersExponents(id, difficulty);
      }
    }
  }

  static MathQuestion _generateTableSpecificQuestion(String id, int tableNumber, int index) {
    int multiplier = (index % 10) + 1;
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

  static MathQuestion _generateBodmas(String id, String difficulty) {
    int a = _rng.nextInt(10) + 2;
    int b = _rng.nextInt(8) + 2;
    int c = _rng.nextInt(10) + 1;
    int ans = (a * b) + c;

    final expression = '($a × $b) + $c = ?';
    final explanation = 'Follow BODMAS: Multiply first ($a × $b = ${a * b}), then add $c to get $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'BODMAS',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateFractionsDecimals(String id, String difficulty) {
    final isFraction = _rng.nextBool();
    if (isFraction) {
      int num1 = _rng.nextInt(3) + 1;
      int num2 = _rng.nextInt(3) + 1;
      int ans = num1 + num2;
      final expression = '$num1/4 + $num2/4 = ?/4';
      final explanation = 'Same denominator (4), so add numerators: $num1 + $num2 = $ans.';
      final options = _generateDistractors(ans);

      return MathQuestion(
        id: id,
        expression: expression,
        correctAnswer: '$ans',
        options: options,
        explanation: explanation,
        topic: 'Fractions',
        difficulty: difficulty,
        inputType: QuestionInputType.mcq,
      );
    } else {
      double a = (_rng.nextInt(9) + 1) * 0.1;
      double b = (_rng.nextInt(9) + 1) * 0.1;
      double ans = double.parse((a + b).toStringAsFixed(1));

      final expression = '${a.toStringAsFixed(1)} + ${b.toStringAsFixed(1)} = ?';
      final explanation = '${a.toStringAsFixed(1)} + ${b.toStringAsFixed(1)} = ${ans.toStringAsFixed(1)}.';
      final options = [
        ans.toStringAsFixed(1),
        (ans + 0.1).toStringAsFixed(1),
        (ans - 0.1).toStringAsFixed(1),
        (ans + 0.5).toStringAsFixed(1),
      ]..shuffle(_rng);

      return MathQuestion(
        id: id,
        expression: expression,
        correctAnswer: ans.toStringAsFixed(1),
        options: options,
        explanation: explanation,
        topic: 'Decimals',
        difficulty: difficulty,
        inputType: QuestionInputType.mcq,
      );
    }
  }

  static MathQuestion _generateRatiosProportions(String id, String difficulty) {
    int r1 = _rng.nextInt(4) + 1;
    int r2 = _rng.nextInt(4) + 1;
    int multiplier = _rng.nextInt(10) + 2;

    int totalParts = r1 + r2;
    int totalAmount = totalParts * multiplier;
    int ans = r1 * multiplier;

    final expression = 'Ratio $r1:$r2 of $totalAmount (Find part $r1) = ?';
    final explanation = 'Total parts = $r1 + $r2 = $totalParts. 1 part = $totalAmount ÷ $totalParts = $multiplier. Part $r1 = $r1 × $multiplier = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Ratios',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateAverages(String id, String difficulty) {
    int a = _rng.nextInt(20) + 5;
    int b = _rng.nextInt(20) + 5;
    int c = _rng.nextInt(20) + 5;
    int sum = a + b + c;

    // Adjust sum to be divisible by 3
    int rem = sum % 3;
    c = c + (3 - rem);
    sum = a + b + c;
    int ans = sum ~/ 3;

    final expression = 'Average of $a, $b, $c = ?';
    final explanation = 'Sum = $a + $b + $c = $sum. Average = $sum ÷ 3 = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Averages',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generatePowersExponents(String id, String difficulty) {
    int base = _rng.nextInt(4) + 2;
    int exp = _rng.nextInt(3) + 2;
    int ans = pow(base, exp).toInt();

    final expression = '$base^$exp = ?';
    final explanation = '$base^$exp means $base multiplied by itself $exp times = $ans.';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Powers',
      difficulty: difficulty,
      inputType: QuestionInputType.mcq,
    );
  }

  static MathQuestion _generateMentalShortcuts(String id, String difficulty) {
    int tens = _rng.nextInt(8) + 1;
    int ones = _rng.nextInt(8) + 1;
    int num = (tens * 10) + ones;
    int ans = num * 11;

    final expression = '$num × 11 = ?';
    final explanation = 'Shortcut: Add digits ($tens + $ones = ${tens + ones}) and place in between ($num × 11 = $ans).';
    final options = _generateDistractors(ans);

    return MathQuestion(
      id: id,
      expression: expression,
      correctAnswer: '$ans',
      options: options,
      explanation: explanation,
      topic: 'Mental Shortcuts',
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
