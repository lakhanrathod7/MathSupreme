import 'package:flutter_test/flutter_test.dart';
import 'package:math/core/models/rank_system.dart';

void main() {
  group('MathSupreme Competitive Ranking System Tests', () {
    test('Verify Rank 1: Rookie (Levels 1–50)', () {
      final r1 = RankSystem.getRankForLevel(1);
      final r50 = RankSystem.getRankForLevel(50);

      expect(r1.name, 'Rookie');
      expect(r1.fullRankTitle, 'Rookie');
      expect(r50.name, 'Rookie');
      expect(r50.endLevel, 50);
    });

    test('Verify Rank 2: Beginner (Level 51 -> Level 110)', () {
      final r51 = RankSystem.getRankForLevel(51);
      final r110 = RankSystem.getRankForLevel(110);

      expect(r51.name, 'Beginner');
      expect(r110.name, 'Beginner');
      expect(r110.startLevel, 51);
      expect(r110.endLevel, 110);
    });

    test('Verify Rank 3: Contender (Level 111 -> Level 180)', () {
      final r111 = RankSystem.getRankForLevel(111);
      final r180 = RankSystem.getRankForLevel(180);

      expect(r111.name, 'Contender');
      expect(r180.name, 'Contender');
      expect(r180.endLevel, 180);
    });

    test('Verify Rank 4: Challenger (Level 181 -> Level 260)', () {
      final r181 = RankSystem.getRankForLevel(181);
      final r260 = RankSystem.getRankForLevel(260);

      expect(r181.name, 'Challenger');
      expect(r260.name, 'Challenger');
      expect(r260.endLevel, 260);
    });

    test('Verify Rank 5: Specialist (Level 261 -> Level 350)', () {
      final r261 = RankSystem.getRankForLevel(261);
      final r350 = RankSystem.getRankForLevel(350);

      expect(r261.name, 'Specialist');
      expect(r350.name, 'Specialist');
      expect(r350.endLevel, 350);
    });

    test('Verify Rank 6: Expert (Level 351 -> Level 450)', () {
      final r351 = RankSystem.getRankForLevel(351);
      final r450 = RankSystem.getRankForLevel(450);

      expect(r351.name, 'Expert');
      expect(r450.name, 'Expert');
      expect(r450.endLevel, 450);
    });

    test('Verify Rank 7: Master (Level 451 -> Level 560)', () {
      final r451 = RankSystem.getRankForLevel(451);
      final r560 = RankSystem.getRankForLevel(560);

      expect(r451.name, 'Master');
      expect(r560.name, 'Master');
      expect(r560.endLevel, 560);
    });

    test('Verify Rank 8: Elite Master (Level 561 -> Level 680)', () {
      final r561 = RankSystem.getRankForLevel(561);
      final r680 = RankSystem.getRankForLevel(680);

      expect(r561.name, 'Elite Master');
      expect(r680.name, 'Elite Master');
      expect(r680.endLevel, 680);
    });

    test('Verify Rank 9: Grandmaster (Level 681 -> Level 810)', () {
      final r681 = RankSystem.getRankForLevel(681);
      final r810 = RankSystem.getRankForLevel(810);

      expect(r681.name, 'Grandmaster');
      expect(r810.name, 'Grandmaster');
      expect(r810.endLevel, 810);
    });

    test('Verify Rank 10: Supreme Grandmaster (Level 811 -> Level 950)', () {
      final r811 = RankSystem.getRankForLevel(811);
      final r950 = RankSystem.getRankForLevel(950);

      expect(r811.name, 'Supreme Grandmaster');
      expect(r950.name, 'Supreme Grandmaster');
      expect(r950.endLevel, 950);
    });

    test('Verify Rank 11: MathSupreme (Level 951 -> Level 1100)', () {
      final r951 = RankSystem.getRankForLevel(951);
      final r1100 = RankSystem.getRankForLevel(1100);

      expect(r951.name, 'MathSupreme');
      expect(r951.fullRankTitle, 'MathSupreme');
      expect(r1100.name, 'MathSupreme');
      expect(r1100.endLevel, 1100);
    });

    test('Verify Infinite Progression Post Level 1100 (MathSupreme I, II, III...)', () {
      final r1101 = RankSystem.getRankForLevel(1101);
      expect(r1101.name, 'MathSupreme');
      expect(r1101.division, 'I');
      expect(r1101.fullRankTitle, 'MathSupreme I');
      expect(r1101.startLevel, 1101);
      expect(r1101.endLevel, 1250);

      final r1250 = RankSystem.getRankForLevel(1250);
      expect(r1250.fullRankTitle, 'MathSupreme I');

      final r1251 = RankSystem.getRankForLevel(1251);
      expect(r1251.fullRankTitle, 'MathSupreme II');
      expect(r1251.startLevel, 1251);
      expect(r1251.endLevel, 1400);

      final r1401 = RankSystem.getRankForLevel(1401);
      expect(r1401.fullRankTitle, 'MathSupreme III');
    });
  });
}
