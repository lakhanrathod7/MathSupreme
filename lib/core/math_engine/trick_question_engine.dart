import 'dart:math';
import '../models/math_question.dart';

class TrickPracticeQuestion {
  final String id;
  final String trickId;
  final int stage; // 1: Understand Rule, 2: Apply Method, 3: Independent Challenge
  final String stageTitle;
  final String questionText;
  final String? mathExpression;
  final String correctAnswer;
  final List<String> options;
  final String hint;
  final String detailedSolution;
  final QuestionInputType inputType;

  const TrickPracticeQuestion({
    required this.id,
    required this.trickId,
    required this.stage,
    required this.stageTitle,
    required this.questionText,
    this.mathExpression,
    required this.correctAnswer,
    required this.options,
    required this.hint,
    required this.detailedSolution,
    this.inputType = QuestionInputType.mcq,
  });
}

class TrickQuestionEngine {
  static final Random _rng = Random();

  static List<TrickPracticeQuestion> generateSessionQuestions(String trickId, {int count = 5}) {
    final List<TrickPracticeQuestion> session = [];

    // Stage 1 (Understand Rule - 1 question)
    session.add(_generateStage1(trickId, 0));

    // Stage 2 (Apply Method - 2 questions)
    session.add(_generateStage2(trickId, 1));
    session.add(_generateStage2(trickId, 2));

    // Stage 3 (Independent Challenge - 2 questions)
    session.add(_generateStage3(trickId, 3));
    session.add(_generateStage3(trickId, 4));

    return session;
  }

  // ---------------------------------------------------------------------------
  // STAGE 1: UNDERSTAND THE RULE (Method / Next Step Choice)
  // ---------------------------------------------------------------------------

  static TrickPracticeQuestion _generateStage1(String trickId, int index) {
    final id = 'tr_q_s1_${trickId}_${_rng.nextInt(100000)}';

    switch (trickId) {
      case 'left_to_right_addition':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'When using Left-to-Right addition for 47 + 38, what is the best first step?',
          mathExpression: '47 + 38 = ?',
          correctAnswer: 'Add the tens: 40 + 30 = 70',
          options: [
            'Add the tens: 40 + 30 = 70',
            'Add the units: 7 + 8 = 15 first',
            'Subtract 47 from 100',
            'Multiply 47 by 38',
          ],
          hint: 'Remember: In Left-to-Right addition, start with the highest place value!',
          detailedSolution: 'Step 1 of Left-to-Right addition is adding the largest place value first: 40 + 30 = 70.',
        );

      case 'friendly_numbers':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'How do you make a friendly number to solve 49 + 36?',
          mathExpression: '49 + 36 = ?',
          correctAnswer: 'Borrow 1 from 36 to turn 49 into 50',
          options: [
            'Borrow 1 from 36 to turn 49 into 50',
            'Subtract 10 from 49',
            'Add 1 to both 49 and 36',
            'Divide 36 by 2',
          ],
          hint: 'Look for the number closest to a round 10!',
          detailedSolution: '49 is only 1 away from 50. Taking 1 from 36 makes the sum 50 + 35 = 85.',
        );

      case 'compensation_addition':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'When solving 398 + 267 with Compensation Addition, what should you do after adding 400 + 267 = 667?',
          mathExpression: '398 + 267 = ?',
          correctAnswer: 'Subtract 2 because we added 2 extra in rounding',
          options: [
            'Subtract 2 because we added 2 extra in rounding',
            'Add 2 more to 667',
            'Divide 667 by 2',
            'Do nothing, 667 is the answer',
          ],
          hint: 'You added +2 extra to make 398 into 400. You must compensate!',
          detailedSolution: 'Because 398 was rounded up by +2 to 400, you must subtract 2 at the end: 667 - 2 = 665.',
        );

      case 'equal_adjustment_subtraction':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'To solve 803 - 398 using Equal Adjustment, what should you do to BOTH numbers?',
          mathExpression: '803 - 398 = ?',
          correctAnswer: 'Add 2 to both numbers to make 398 a clean 400',
          options: [
            'Add 2 to both numbers to make 398 a clean 400',
            'Subtract 2 from 803 and add 2 to 398',
            'Add 2 to 398 only',
            'Subtract 398 from 1000',
          ],
          hint: 'Equal adjustment requires modifying BOTH numbers by the EXACT SAME amount!',
          detailedSolution: 'Adding 2 to both turns 803 - 398 into 805 - 400 = 405.',
        );

      case 'count_up_subtraction':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'To solve 500 - 367 by Counting Up, what is your starting point?',
          mathExpression: '500 - 367 = ?',
          correctAnswer: 'Start at 367 and jump up to 500',
          options: [
            'Start at 367 and jump up to 500',
            'Start at 500 and subtract 300',
            'Start at 1000',
            'Start at 0',
          ],
          hint: 'Count-Up starts at the smaller subtrahend number!',
          detailedSolution: 'Start at 367: jump +3 to 370, +30 to 400, +100 to 500. Total = 133.',
        );

      case 'multiplication_by_9':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'What is the core rule to multiply N × 9 mentally?',
          mathExpression: 'N × 9 = ?',
          correctAnswer: '(N × 10) - N',
          options: [
            '(N × 10) - N',
            '(N × 10) - 9',
            '(N × 9) + 10',
            '(N ÷ 2) × 10',
          ],
          hint: 'Since 9 = 10 - 1, multiply by 10 and subtract the number itself!',
          detailedSolution: 'N × 9 = N × (10 - 1) = N × 10 - N.',
        );

      case 'multiplication_by_5':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'How do you multiply any number N by 5 quickly?',
          mathExpression: 'N × 5 = ?',
          correctAnswer: 'Halve N, then multiply by 10',
          options: [
            'Halve N, then multiply by 10',
            'Double N, then divide by 10',
            'Divide N by 5',
            'Square N',
          ],
          hint: '5 is equal to 10 divided by 2!',
          detailedSolution: 'N × 5 = (N ÷ 2) × 10.',
        );

      case 'multiplication_by_25':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'What is the shortcut formula for multiplying N × 25?',
          mathExpression: 'N × 25 = ?',
          correctAnswer: '(N ÷ 4) × 100',
          options: [
            '(N ÷ 4) × 100',
            '(N ÷ 2) × 100',
            '(N × 4) ÷ 100',
            '(N × 25) ÷ 2',
          ],
          hint: '25 is a quarter of 100 (100 ÷ 4)!',
          detailedSolution: 'N × 25 = (N ÷ 4) × 100.',
        );

      case 'distributive_multiplication':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'How do you apply distributive multiplication to 23 × 14?',
          mathExpression: '23 × 14 = ?',
          correctAnswer: 'Calculate (23 × 10) + (23 × 4)',
          options: [
            'Calculate (23 × 10) + (23 × 4)',
            'Calculate (20 × 10) + (3 × 4)',
            'Multiply 23 × 14 directly',
            'Calculate 23 × 100 ÷ 14',
          ],
          hint: 'Split 14 into 10 + 4, then multiply 23 by each part!',
          detailedSolution: '23 × 14 = 23 × (10 + 4) = 230 + 92 = 322.',
        );

      case 'multiplication_by_11_carry':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'When multiplying 57 × 11, the sum of digits is 5 + 7 = 12. What do you do with the 12?',
          mathExpression: '57 × 11 = ?',
          correctAnswer: 'Place 2 in the middle and carry 1 to add to the first digit 5',
          options: [
            'Place 2 in the middle and carry 1 to add to the first digit 5',
            'Write 12 in the middle',
            'Drop the 1 and keep only 2',
            'Multiply 5 × 7',
          ],
          hint: 'Keep the units digit in middle (2) and carry the tens (1) to the front digit!',
          detailedSolution: '57 × 11 ➔ Middle sum = 12 ➔ 2 stays in middle, 1 carries to 5 making (5+1)=6 ➔ 627.',
        );

      case 'division_by_5':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'What is the shortcut formula for dividing N ÷ 5?',
          mathExpression: 'N ÷ 5 = ?',
          correctAnswer: 'Double N, then divide by 10 (shift decimal left)',
          options: [
            'Double N, then divide by 10 (shift decimal left)',
            'Halve N, then multiply by 10',
            'Divide N by 10 and subtract 5',
            'Multiply N by 5',
          ],
          hint: 'Dividing by 5 is equivalent to doubling and dividing by 10!',
          detailedSolution: 'N ÷ 5 = (N × 2) ÷ 10.',
        );

      case 'division_by_25':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'What is the shortcut formula for dividing N ÷ 25?',
          mathExpression: 'N ÷ 25 = ?',
          correctAnswer: 'Multiply N by 4, then divide by 100',
          options: [
            'Multiply N by 4, then divide by 100',
            'Divide N by 4, then multiply by 100',
            'Multiply N by 25',
            'Divide N by 10 twice',
          ],
          hint: 'Dividing by 25 is multiplying by 4/100!',
          detailedSolution: 'N ÷ 25 = (N × 4) ÷ 100.',
        );

      case 'percentage_anchors':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'How do you find 15% of 240 using anchor percentages?',
          mathExpression: '15% of 240 = ?',
          correctAnswer: 'Find 10% (24), find 5% (12), and add them: 24 + 12 = 36',
          options: [
            'Find 10% (24), find 5% (12), and add them: 24 + 12 = 36',
            'Multiply 15 × 240',
            'Divide 240 by 15',
            'Take half of 240',
          ],
          hint: '15% = 10% + 5%. 5% is half of 10%!',
          detailedSolution: '10% of 240 = 24. 5% = 12. Total = 36.',
        );

      case 'percentage_swapping':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'What is the percentage swapping rule for 18% of 50?',
          mathExpression: '18% of 50 = ?',
          correctAnswer: '18% of 50 = 50% of 18',
          options: [
            '18% of 50 = 50% of 18',
            '18% of 50 = 18% of 100',
            '18% of 50 = 50 × 18',
            '18% of 50 = 18 ÷ 50',
          ],
          hint: 'a% of b is always equal to b% of a!',
          detailedSolution: '18% of 50 = 50% of 18 = 9.',
        );

      case 'reverse_percentages':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'If a product costs ₹640 after a 20% discount, what percentage of the original price does ₹640 represent?',
          mathExpression: 'Discounted Price = ₹640 (20% off)',
          correctAnswer: '80% of the original price',
          options: [
            '80% of the original price',
            '120% of the original price',
            '20% of the original price',
            '100% of the original price',
          ],
          hint: 'Original price is 100%. After 20% discount, 100% - 20% remains!',
          detailedSolution: '100% - 20% = 80%. So ₹640 represents 80% of original price.',
        );

      case 'successive_percentage_changes':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'What is the formula for net percentage change for successive changes A and B?',
          mathExpression: 'Net % Change = ?',
          correctAnswer: 'A + B + (A × B) / 100',
          options: [
            'A + B + (A × B) / 100',
            'A + B',
            'A × B',
            '(A + B) / 2',
          ],
          hint: 'Formula includes linear sum A+B plus compound term (AB/100)!',
          detailedSolution: 'Net % = A + B + (AB / 100).',
        );

      case 'divisibility_rules':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'How do you check if a number is divisible by 9?',
          mathExpression: 'Divisibility Rule by 9',
          correctAnswer: 'Sum all digits. If sum is divisible by 9, so is the number',
          options: [
            'Sum all digits. If sum is divisible by 9, so is the number',
            'Check if last digit is 9',
            'Check if last 2 digits are divisible by 9',
            'Check if number is odd',
          ],
          hint: 'Divisibility by 3 and 9 both depend on the sum of all digits!',
          detailedSolution: 'A number is divisible by 9 if and only if the sum of its digits is divisible by 9.',
        );

      case 'estimation_checking':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'When casting out nines to verify multiplication A × B = C, what must match?',
          mathExpression: 'Digital Root Rule',
          correctAnswer: 'Digital root of (Dr(A) × Dr(B)) must equal Digital root of C',
          options: [
            'Digital root of (Dr(A) × Dr(B)) must equal Digital root of C',
            'Last digit of A must equal last digit of B',
            'Number of digits in A must equal B',
            'A + B must equal C',
          ],
          hint: 'Digital roots are multiplicative: Dr(A × B) = Dr(Dr(A) × Dr(B))!',
          detailedSolution: 'Casting out nines checks modular congruence mod 9: Dr(A × B) = Dr(C).',
        );

      case 'urdhva_tiryagbhyam':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'In Vedic Urdhva-Tiryagbhyam (Vertical & Crosswise) for 23 × 14, what is the middle step?',
          mathExpression: '23 × 14 (Middle Step)',
          correctAnswer: 'Cross-multiply digits and sum: (2×4) + (3×1)',
          options: [
            'Cross-multiply digits and sum: (2×4) + (3×1)',
            'Multiply tens digits: 2 × 1',
            'Multiply unit digits: 3 × 4',
            'Add 23 + 14',
          ],
          hint: 'Urdhva-Tiryagbhyam middle step is CROSSWISE multiplication of digits!',
          detailedSolution: 'Middle step is crosswise: (2×4) + (3×1) = 8 + 3 = 11.',
        );

      case 'nikhilam_multiplication':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'In Vedic Nikhilam multiplication of 98 × 97 near base 100, what are the deficits?',
          mathExpression: '98 × 97 (Base 100)',
          correctAnswer: 'Deficits from 100 are -02 and -03',
          options: [
            'Deficits from 100 are -02 and -03',
            'Deficits are +2 and +3',
            'Deficits are 98 and 97',
            'Deficits are 10 and 100',
          ],
          hint: 'Deficit is (Number - Base) = (98 - 100 = -2, 97 - 100 = -3)!',
          detailedSolution: 'Deficits from base 100: 98 is -2, 97 is -3.',
        );

      case 'ekadhikena_purvena':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'To square 75 using Ekadhikena Purvena, what do you multiply by next integer (n + 1)?',
          mathExpression: '75² = ?',
          correctAnswer: 'Multiply prefix 7 by (7 + 1) = 7 × 8 = 56, then append 25',
          options: [
            'Multiply prefix 7 by (7 + 1) = 7 × 8 = 56, then append 25',
            'Square 7 to get 49, then append 25',
            'Multiply 75 × 5',
            'Add 7 + 5 = 12',
          ],
          hint: 'Prefix n = 7. Multiply n × (n + 1), then attach 25!',
          detailedSolution: '75²: Left part = 7 × 8 = 56. Right part = 25. Result = 5625.',
        );

      case 'trachtenberg_11':
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'In Trachtenberg multiplication by 11, what is the rule for each digit?',
          mathExpression: 'Trachtenberg × 11 Rule',
          correctAnswer: 'Current digit + Right neighbor + Carry',
          options: [
            'Current digit + Right neighbor + Carry',
            '(2 × Current digit) + Right neighbor',
            'Current digit × 11',
            'Right neighbor - Current digit',
          ],
          hint: 'Trachtenberg rule for 11 is: Digit + Neighbor + Carry!',
          detailedSolution: 'Each digit in Trachtenberg ×11 is obtained by adding the current digit to its neighbor on the right plus carry.',
        );

      case 'trachtenberg_12':
      default:
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 1,
          stageTitle: 'Stage 1: Understand the Rule',
          questionText: 'In Trachtenberg multiplication by 12, what is the rule for each digit?',
          mathExpression: 'Trachtenberg × 12 Rule',
          correctAnswer: '(2 × Current digit) + Right neighbor + Carry',
          options: [
            '(2 × Current digit) + Right neighbor + Carry',
            'Current digit + Right neighbor + Carry',
            'Current digit × 12',
            '(3 × Current digit) + Carry',
          ],
          hint: 'Trachtenberg rule for 12 is: DOUBLE the current digit + Neighbor + Carry!',
          detailedSolution: 'For 12: Double each digit, add its right neighbor, and add any carry.',
        );
    }
  }

  // ---------------------------------------------------------------------------
  // STAGE 2: APPLY THE METHOD (Intermediate Calculation Steps)
  // ---------------------------------------------------------------------------

  static TrickPracticeQuestion _generateStage2(String trickId, int index) {
    final id = 'tr_q_s2_${trickId}_${_rng.nextInt(100000)}';

    if (trickId == 'left_to_right_addition') {
      int a10 = (_rng.nextInt(6) + 3) * 10;
      int b10 = (_rng.nextInt(5) + 2) * 10;
      int a0 = _rng.nextInt(8) + 1;
      int b0 = _rng.nextInt(8) + 1;
      int a = a10 + a0;
      int b = b10 + b0;
      int tensSum = a10 + b10;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'For $a + $b, what is the sum of the tens ($a10 + $b10)?',
        mathExpression: '$a + $b = ?',
        correctAnswer: '$tensSum',
        options: _distractorsInt(tensSum),
        hint: 'Extract the tens digits and add them!',
        detailedSolution: '$a10 + $b10 = $tensSum.',
      );
    } else if (trickId == 'compensation_addition') {
      int base = 400;
      int offset = 2;
      int start = base - offset;
      int b = _rng.nextInt(200) + 100;
      int sumRound = base + b;
      int finalAns = sumRound - offset;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'Solve $start + $b by rounding $start to $base ($base + $b = $sumRound). What is the final compensated answer ($sumRound - $offset)?',
        mathExpression: '$start + $b = ($base + $b) - $offset = $sumRound - $offset',
        correctAnswer: '$finalAns',
        options: _distractorsInt(finalAns),
        hint: 'Subtract the extra $offset from $sumRound!',
        detailedSolution: '$sumRound - $offset = $finalAns.',
      );
    } else if (trickId == 'equal_adjustment_subtraction') {
      int minuend = 803;
      int subtrahend = 398;
      int add = 2;
      int adjMin = minuend + add;
      int adjSub = subtrahend + add;
      int ans = adjMin - adjSub;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'In $minuend - $subtrahend, after adding $add to both numbers ($adjMin - $adjSub), what is the intermediate calculation $adjMin - $adjSub?',
        mathExpression: '$adjMin - $adjSub = ?',
        correctAnswer: '$ans',
        options: _distractorsInt(ans),
        hint: 'Subtract $adjSub from $adjMin directly!',
        detailedSolution: '$adjMin - $adjSub = $ans.',
      );
    } else if (trickId == 'multiplication_by_11_carry') {
      int a = _rng.nextInt(4) + 5;
      int b = _rng.nextInt(4) + 5;
      int num = a * 10 + b;
      int digitSum = a + b;
      int ans = num * 11;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'For $num × 11, the sum of digits is $a + $b = $digitSum. Carrying 1 to $a gives (${a + 1}). What is the final answer?',
        mathExpression: '$num × 11 = ?',
        correctAnswer: '$ans',
        options: _distractorsInt(ans),
        hint: 'Front digit: ${a + 1}, Middle digit: ${digitSum % 10}, End digit: $b',
        detailedSolution: '$num × 11 = $ans.',
      );
    } else if (trickId == 'percentage_swapping') {
      int pct = 18;
      int target = 50;
      int ans = 9;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'By percentage swapping, $pct% of $target = $target% of $pct. What is 50% of $pct?',
        mathExpression: '50% of $pct = $pct ÷ 2 = ?',
        correctAnswer: '$ans',
        options: _distractorsInt(ans),
        hint: '50% means dividing by 2!',
        detailedSolution: '$pct ÷ 2 = $ans.',
      );
    } else if (trickId == 'ekadhikena_purvena') {
      int n = 7;
      int prefixMult = n * (n + 1);
      int ans = (prefixMult * 100) + 25;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'To square 75, prefix n = 7. Calculate n × (n + 1) = 7 × 8. What is the left part of the answer?',
        mathExpression: '7 × 8 = ?',
        correctAnswer: '$prefixMult',
        options: _distractorsInt(prefixMult),
        hint: 'Multiply 7 by the next integer 8!',
        detailedSolution: '7 × 8 = 56. Appending 25 yields 5625.',
      );
    } else if (trickId == 'trachtenberg_12') {
      int num = 413;
      int ans = num * 12;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'Using Trachtenberg × 12 on 0413: For hundreds digit 4 with right neighbor 1, calculate (2 × 4) + 1.',
        mathExpression: '(2 × 4) + 1 = ?',
        correctAnswer: '9',
        options: _distractorsInt(9),
        hint: 'Double the 4 and add neighbor 1!',
        detailedSolution: '(2 × 4) + 1 = 8 + 1 = 9.',
      );
    } else {
      // General Stage 2 intermediate calculation
      int a = _rng.nextInt(30) + 10;
      int b = 5;
      int ans = a * b;

      return TrickPracticeQuestion(
        id: id,
        trickId: trickId,
        stage: 2,
        stageTitle: 'Stage 2: Apply the Method',
        questionText: 'Apply the shortcut to calculate $a × 5: What is ($a ÷ 2) × 10?',
        mathExpression: '($a ÷ 2) × 10 = ?',
        correctAnswer: '$ans',
        options: _distractorsInt(ans),
        hint: 'Halve $a then multiply by 10!',
        detailedSolution: '$a × 5 = $ans.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // STAGE 3: INDEPENDENT CHALLENGE (Fresh Problem & Final Answer)
  // ---------------------------------------------------------------------------

  static TrickPracticeQuestion _generateStage3(String trickId, int index) {
    final id = 'tr_q_s3_${trickId}_${_rng.nextInt(100000)}';

    switch (trickId) {
      case 'left_to_right_addition':
        int a = 398;
        int b = 267;
        int ans = a + b;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the sum using Left-to-Right Addition:',
          mathExpression: '$a + $b = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Add hundreds (300+200), add tens (90+60), add units (8+7)!',
          detailedSolution: '$a + $b = (300+200) + (90+60) + (8+7) = 500 + 150 + 15 = $ans.',
          inputType: QuestionInputType.mcq,
        );

      case 'compensation_addition':
        int a = 47;
        int b = 38;
        int ans = a + b;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the total using Compensation Addition:',
          mathExpression: '$a + $b = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Round 38 to 40 ➔ 47 + 40 = 87 ➔ 87 - 2 = 85.',
          detailedSolution: '$a + $b = 47 + 40 - 2 = 85.',
        );

      case 'equal_adjustment_subtraction':
        int minuend = 803;
        int subtrahend = 398;
        int ans = minuend - subtrahend;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the difference using Equal Adjustment Subtraction:',
          mathExpression: '$minuend - $subtrahend = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Add 2 to both 803 and 398 ➔ 805 - 400 = 405.',
          detailedSolution: '$minuend - $subtrahend = (803 + 2) - (398 + 2) = 805 - 400 = $ans.',
        );

      case 'multiplication_by_11_carry':
        int num = _rng.nextBool() ? 57 : 99;
        int ans = num * 11;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the product using 11 Multiplication with Carry:',
          mathExpression: '$num × 11 = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Middle digit = sum of digits. Carry 1 to front digit if sum ≥ 10!',
          detailedSolution: '$num × 11 = $ans.',
        );

      case 'multiplication_by_5':
        int num = 64;
        int ans = num * 5;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the product using Multiplication by 5 shortcut:',
          mathExpression: '$num × 5 = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Halve 64 (32) and append 0 (320)!',
          detailedSolution: '$num × 5 = ($num ÷ 2) × 10 = 32 × 10 = $ans.',
        );

      case 'multiplication_by_25':
        int num = 48;
        int ans = num * 25;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the product using Multiplication by 25 shortcut:',
          mathExpression: '$num × 25 = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Divide 48 by 4 (12) and append 00 (1200)!',
          detailedSolution: '$num × 25 = ($num ÷ 4) × 100 = 12 × 100 = $ans.',
        );

      case 'urdhva_tiryagbhyam':
        int a = 23;
        int b = 14;
        int ans = a * b;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the product using Vedic Urdhva-Tiryagbhyam:',
          mathExpression: '$a × $b = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Right: 3×4=12 (carry 1). Middle: (2×4)+(3×1)+1=12 (carry 1). Left: (2×1)+1=3 ➔ 322.',
          detailedSolution: '$a × $b = $ans.',
        );

      case 'nikhilam_multiplication':
        int a = 98;
        int b = 97;
        int ans = a * b;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the product using Vedic Nikhilam Multiplication:',
          mathExpression: '$a × $b = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Deficits: -2 and -3. Left: 98-3=95. Right: (-2)×(-3)=06 ➔ 9506.',
          detailedSolution: '$a × $b = $ans.',
        );

      case 'ekadhikena_purvena':
        int num = 75;
        int ans = num * num;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the square using Vedic Ekadhikena Purvena:',
          mathExpression: '$num² = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Prefix 7: 7 × 8 = 56. Append 25 ➔ 5625.',
          detailedSolution: '$num² = (7 × 8) | 25 = $ans.',
        );

      case 'trachtenberg_12':
        int num = 413;
        int ans = num * 12;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate the product using Trachtenberg Multiplication by 12:',
          mathExpression: '$num × 12 = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Double each digit and add right neighbor: 0413 × 12 = 4956.',
          detailedSolution: '$num × 12 = $ans.',
        );

      case 'division_by_5':
        int num = 310;
        int ans = num ~/ 5;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate quotient using Division by 5 shortcut:',
          mathExpression: '$num ÷ 5 = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Double 310 (620) and divide by 10 (62)!',
          detailedSolution: '$num ÷ 5 = (310 × 2) ÷ 10 = 620 ÷ 10 = $ans.',
        );

      case 'division_by_25':
        int num = 725;
        int ans = num ~/ 25;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate quotient using Division by 25 shortcut:',
          mathExpression: '$num ÷ 25 = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: 'Multiply 725 by 4 (2900) and divide by 100 (29)!',
          detailedSolution: '$num ÷ 25 = (725 × 4) ÷ 100 = 2900 ÷ 100 = $ans.',
        );

      case 'percentage_swapping':
        int pct = 18;
        int target = 250;
        int ans = 45;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate using Percentage Swapping:',
          mathExpression: '$pct% of $target = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: '18% of 250 = 250% of 18 = 2.5 × 18 = 45!',
          detailedSolution: '$pct% of $target = 250% of 18 = 45.',
        );

      case 'reverse_percentages':
        int finalVal = 640;
        int ans = 800;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Find the original price before discount:',
          mathExpression: 'Price after 20% discount = ₹$finalVal. Original Price = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: '80% = ₹640 ➔ 10% = ₹80 ➔ 100% = ₹800!',
          detailedSolution: '80% = ₹640 ➔ 100% = ₹800.',
        );

      default:
        int num = _rng.nextInt(30) + 15;
        int ans = num * 9;
        return TrickPracticeQuestion(
          id: id,
          trickId: trickId,
          stage: 3,
          stageTitle: 'Stage 3: Independent Challenge',
          questionText: 'Calculate product using Multiplication by 9 shortcut:',
          mathExpression: '$num × 9 = ?',
          correctAnswer: '$ans',
          options: _distractorsInt(ans),
          hint: '($num × 10) - $num!',
          detailedSolution: '$num × 9 = ${num * 10} - $num = $ans.',
        );
    }
  }

  static List<String> _distractorsInt(int correct) {
    final Set<int> set = {correct};

    final list = [
      correct + 1,
      correct - 1,
      correct + 2,
      correct - 2,
      correct + 10,
      correct - 10,
      correct + 5,
      correct - 5,
      correct + 20,
    ];

    for (var v in list) {
      if (v > 0 && v != correct) {
        set.add(v);
      }
      if (set.length >= 4) break;
    }

    while (set.length < 4) {
      int extra = correct + _rng.nextInt(20) + 3;
      if (extra > 0) set.add(extra);
    }

    final result = set.map((e) => '$e').toList();
    result.shuffle(_rng);
    return result;
  }
}
