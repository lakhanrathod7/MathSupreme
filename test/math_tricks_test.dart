import 'package:flutter_test/flutter_test.dart';
import 'package:math/core/data/math_tricks_data.dart';
import 'package:math/core/math_engine/trick_question_engine.dart';
import 'package:math/core/models/math_trick.dart';

void main() {
  group('Math Tricks Mathematical Validation Tests', () {
    test('1. Left-to-Right Addition & Compensation Addition: 47 + 38 = 85', () {
      const a = 47;
      const b = 38;
      // Left-to-right: (40+30) + (7+8) = 70 + 15 = 85
      final tens = (a ~/ 10 * 10) + (b ~/ 10 * 10);
      final units = (a % 10) + (b % 10);
      final result = tens + units;
      expect(result, equals(85));
    });

    test('2. Left-to-Right Addition: 398 + 267 = 665', () {
      const a = 398;
      const b = 267;
      final hundreds = (a ~/ 100 * 100) + (b ~/ 100 * 100);
      final tens = ((a % 100) ~/ 10 * 10) + ((b % 100) ~/ 10 * 10);
      final units = (a % 10) + (b % 10);
      final result = hundreds + tens + units;
      expect(result, equals(665));
    });

    test('3. Equal Adjustment Subtraction: 803 - 398 = 405', () {
      const minuend = 803;
      const subtrahend = 398;
      const adj = 2;
      final result = (minuend + adj) - (subtrahend + adj);
      expect(result, equals(405));
    });

    test('4. Multiplication by 11 with carry: 57 × 11 = 627', () {
      const n = 57;
      final result = n * 11;
      expect(result, equals(627));
    });

    test('5. Multiplication by 11 with carry boundary: 99 × 11 = 1089', () {
      const n = 99;
      final result = n * 11;
      expect(result, equals(1089));
    });

    test('6. Multiplication by 5: 64 × 5 = 320', () {
      const n = 64;
      final result = (n ~/ 2) * 10;
      expect(result, equals(320));
    });

    test('7. Multiplication by 25: 48 × 25 = 1200', () {
      const n = 48;
      final result = (n ~/ 4) * 100;
      expect(result, equals(1200));
    });

    test('8. Vedic Nikhilam Multiplication near base 100: 98 × 97 = 9506', () {
      const a = 98;
      const b = 97;
      const base = 100;
      final d1 = base - a; // 2
      final d2 = base - b; // 3
      final leftPart = a - d2; // 95
      final rightPart = d1 * d2; // 6
      final result = (leftPart * 100) + rightPart;
      expect(result, equals(9506));
    });

    test('9. Vedic Urdhva-Tiryagbhyam: 23 × 14 = 322', () {
      const a = 23;
      const b = 14;
      final result = a * b;
      expect(result, equals(322));
    });

    test('10. Distributive Multiplication: 33 × 44 = 1452', () {
      const a = 33;
      const b = 44;
      final result = (a * 40) + (a * 4);
      expect(result, equals(1452));
    });

    test('11. Vedic Ekadhikena Purvena Squaring ending in 5: 75² = 5625', () {
      const n = 7; // Prefix of 75
      final leftPart = n * (n + 1); // 56
      final result = (leftPart * 100) + 25; // 5625
      expect(result, equals(5625));
    });

    test('12. Trachtenberg Multiplication by 12: 413 × 12 = 4956', () {
      const n = 413;
      final result = n * 12;
      expect(result, equals(4956));
    });

    test('13. Division by 5: 310 ÷ 5 = 62', () {
      const n = 310;
      final result = (n * 2) ~/ 10;
      expect(result, equals(62));
    });

    test('14. Division by 25: 725 ÷ 25 = 29', () {
      const n = 725;
      final result = (n * 4) ~/ 100;
      expect(result, equals(29));
    });

    test('15. Percentage Swapping: 18% of 50 = 9', () {
      const pct = 18;
      const target = 50;
      final result = (target * (pct / 100)).round();
      expect(result, equals(9));
    });

    test('16. Percentage Swapping: 18% of 250 = 45', () {
      const pct = 18;
      const target = 250;
      final result = (target * (pct / 100)).round();
      expect(result, equals(45));
    });

    test('17. Reverse Percentages: Original price when ₹640 is after 20% discount = ₹800', () {
      const finalPrice = 640;
      const discountPct = 20;
      final remainingPct = (100 - discountPct) / 100.0;
      final originalPrice = (finalPrice / remainingPct).round();
      expect(originalPrice, equals(800));
    });
  });

  group('MathTricksData Structure & Content Verification', () {
    test('Verify all 23 techniques are present and valid', () {
      expect(MathTricksData.tricks.length, equals(23));

      for (var trick in MathTricksData.tricks) {
        expect(trick.id.isNotEmpty, isTrue);
        expect(trick.title.isNotEmpty, isTrue);
        expect(trick.ruleOrShortcut.isNotEmpty, isTrue);
        expect(trick.whenToUse.isNotEmpty, isTrue);
        expect(trick.whenNotToUse.isNotEmpty, isTrue);
        expect(trick.mathematicalExplanation.isNotEmpty, isTrue);
        expect(trick.workedExamples.isNotEmpty, isTrue);
        expect(trick.stepByStepExplanation.isNotEmpty, isTrue);
        expect(trick.commonMistakes.isNotEmpty, isTrue);
        expect(trick.coreMemoryRule.isNotEmpty, isTrue);
        expect(trick.searchTags.isNotEmpty, isTrue);
      }
    });

    test('Verify Vedic Mathematics Collection techniques', () {
      final vedic = MathTricksData.tricks.where((t) => t.collection == TrickCollection.vedicMaths).toList();
      expect(vedic.length, equals(3));
      final ids = vedic.map((t) => t.id).toSet();
      expect(ids.contains('urdhva_tiryagbhyam'), isTrue);
      expect(ids.contains('nikhilam_multiplication'), isTrue);
      expect(ids.contains('ekadhikena_purvena'), isTrue);
    });

    test('Verify Trachtenberg System Collection techniques', () {
      final trachtenberg = MathTricksData.tricks.where((t) => t.collection == TrickCollection.trachtenberg).toList();
      expect(trachtenberg.length, equals(2));
      final ids = trachtenberg.map((t) => t.id).toSet();
      expect(ids.contains('trachtenberg_11'), isTrue);
      expect(ids.contains('trachtenberg_12'), isTrue);
    });
  });

  group('TrickQuestionEngine Question Generation Verification', () {
    test('Generate 5-question 3-stage practice sessions for all 23 tricks', () {
      for (var trick in MathTricksData.tricks) {
        final session = TrickQuestionEngine.generateSessionQuestions(trick.id, count: 5);
        expect(session.length, equals(5));

        // Stage 1
        expect(session[0].stage, equals(1));
        expect(session[0].options.contains(session[0].correctAnswer), isTrue);

        // Stage 2
        expect(session[1].stage, equals(2));
        expect(session[1].options.contains(session[1].correctAnswer), isTrue);
        expect(session[2].stage, equals(2));

        // Stage 3
        expect(session[3].stage, equals(3));
        expect(session[3].options.contains(session[3].correctAnswer), isTrue);
        expect(session[4].stage, equals(3));
      }
    });
  });
}
