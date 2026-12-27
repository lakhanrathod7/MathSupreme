import 'package:flutter_test/flutter_test.dart';
import 'package:math/core/data/adventure_data.dart';
import 'package:math/core/math_engine/math_question_engine.dart';
import 'package:math/core/models/math_skill_type.dart';
import 'package:math/core/models/rank_system.dart';
import 'package:math/core/models/skill_performance.dart';

void main() {
  group('MathSupreme Upgraded Competitive Ranking System Tests', () {
    test('Verify Rank Calculations for Levels 1 to 1100', () {
      expect(RankSystem.getRankForLevel(1).name, 'Rookie');
      expect(RankSystem.getRankForLevel(50).name, 'Rookie');

      expect(RankSystem.getRankForLevel(51).name, 'Beginner');
      expect(RankSystem.getRankForLevel(110).name, 'Beginner');

      expect(RankSystem.getRankForLevel(111).name, 'Contender');
      expect(RankSystem.getRankForLevel(180).name, 'Contender');

      expect(RankSystem.getRankForLevel(181).name, 'Challenger');
      expect(RankSystem.getRankForLevel(260).name, 'Challenger');

      expect(RankSystem.getRankForLevel(261).name, 'Specialist');
      expect(RankSystem.getRankForLevel(350).name, 'Specialist');

      expect(RankSystem.getRankForLevel(351).name, 'Expert');
      expect(RankSystem.getRankForLevel(450).name, 'Expert');

      expect(RankSystem.getRankForLevel(451).name, 'Master');
      expect(RankSystem.getRankForLevel(560).name, 'Master');

      expect(RankSystem.getRankForLevel(561).name, 'Elite Master');
      expect(RankSystem.getRankForLevel(680).name, 'Elite Master');

      expect(RankSystem.getRankForLevel(681).name, 'Grandmaster');
      expect(RankSystem.getRankForLevel(810).name, 'Grandmaster');

      expect(RankSystem.getRankForLevel(811).name, 'Supreme Grandmaster');
      expect(RankSystem.getRankForLevel(950).name, 'Supreme Grandmaster');

      expect(RankSystem.getRankForLevel(951).name, 'MathSupreme');
      expect(RankSystem.getRankForLevel(1100).name, 'MathSupreme');
    });

    test('Verify Infinite Division Calculation Post Level 1100', () {
      final r1101 = RankSystem.getRankForLevel(1101);
      expect(r1101.fullRankTitle, 'MathSupreme I');
      expect(r1101.startLevel, 1101);
      expect(r1101.endLevel, 1250);

      final r1251 = RankSystem.getRankForLevel(1251);
      expect(r1251.fullRankTitle, 'MathSupreme II');
      expect(r1251.startLevel, 1251);
      expect(r1251.endLevel, 1400);

      final r1401 = RankSystem.getRankForLevel(1401);
      expect(r1401.fullRankTitle, 'MathSupreme III');
    });

    test('Verify Level Generation & Skill Pool Integration', () {
      final level50 = AdventureData.getLevel(50);
      expect(level50.levelNumber, 50);

      final questions = MathQuestionEngine.generateMixedAdventureQuestions(
        skillsPool: level50.skillsPool,
        difficulty: level50.difficulty,
        count: level50.questionCount,
      );

      expect(questions.length, level50.questionCount);
      final expressions = questions.map((q) => q.expression).toSet();
      expect(expressions.length, questions.length);
    });

    test('Verify SkillPerformance Mastery Formula', () {
      const perf = SkillPerformance(
        skill: MathSkillType.additionSubtraction,
        totalAttempts: 10,
        correctCount: 9,
        totalTimeSeconds: 40.0,
      );

      expect(perf.accuracyPercentage, 90.0);
      expect(perf.avgTimeSeconds, 4.0);
      expect(perf.masteryLevel, 1.0);
    });
  });
}
