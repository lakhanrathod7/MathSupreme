import '../models/math_trick.dart';

class MathTricksData {
  MathTricksData._();

  static final List<MathTrick> tricks = [
    const MathTrick(
      id: 'trick_11',
      title: 'Multiply any 2-digit number by 11',
      category: 'Multiplication Tricks',
      shortDescription: 'Add the two digits together and put the sum in the middle!',
      explanation: 'To multiply any two-digit number by 11, separate the two digits, add them up, and insert the result in between.',
      whyItWorks: '11 × (10a + b) = 100a + 10(a + b) + b.',
      steps: [
        MathTrickStep(
          stepNumber: 1,
          title: 'Separate the digits',
          description: 'Take 43. Separate 4 and 3: [4 _ 3]',
          exampleCalculation: '4 _ 3',
        ),
        MathTrickStep(
          stepNumber: 2,
          title: 'Add the two digits',
          description: '4 + 3 = 7',
          exampleCalculation: '4 + 3 = 7',
        ),
        MathTrickStep(
          stepNumber: 3,
          title: 'Insert sum in the middle',
          description: 'Place 7 in the middle: 473!',
          exampleCalculation: '43 × 11 = 473',
        ),
      ],
      practiceQuestion: '35 × 11 = ?',
      practiceAnswer: '385',
      practiceOptions: ['385', '355', '395', '375'],
    ),
    const MathTrick(
      id: 'trick_sq5',
      title: 'Squaring numbers ending in 5',
      category: 'Square Tricks',
      shortDescription: 'Multiply tens digit by (tens + 1) and append 25.',
      explanation: 'Any number ending in 5 squared always ends in 25. The prefix is n × (n + 1).',
      whyItWorks: '(10n + 5)² = 100n(n+1) + 25.',
      steps: [
        MathTrickStep(
          stepNumber: 1,
          title: 'Identify tens digit (N)',
          description: 'For 65², the tens digit is 6.',
          exampleCalculation: 'N = 6',
        ),
        MathTrickStep(
          stepNumber: 2,
          title: 'Multiply N by (N + 1)',
          description: '6 × (6 + 1) = 6 × 7 = 42',
          exampleCalculation: '6 × 7 = 42',
        ),
        MathTrickStep(
          stepNumber: 3,
          title: 'Attach 25 at the end',
          description: '42 followed by 25 = 4225!',
          exampleCalculation: '65² = 4225',
        ),
      ],
      practiceQuestion: '45² = ?',
      practiceAnswer: '2025',
      practiceOptions: ['2025', '2425', '1625', '2225'],
    ),
    const MathTrick(
      id: 'trick_pct_swap',
      title: 'Reversible Percentages (X% of Y = Y% of X)',
      category: 'Percentage Tricks',
      shortDescription: 'Swap percentage numbers when one is easier to calculate.',
      explanation: 'Percentages are commutative. If finding 16% of 50 is tricky, calculate 50% of 16 instead!',
      whyItWorks: '(x/100) × y = (y/100) × x.',
      steps: [
        MathTrickStep(
          stepNumber: 1,
          title: 'Identify the hard calculation',
          description: 'Calculate 18% of 50.',
          exampleCalculation: '18% × 50',
        ),
        MathTrickStep(
          stepNumber: 2,
          title: 'Swap the percentage sign',
          description: 'Change to 50% of 18.',
          exampleCalculation: '50% × 18',
        ),
        MathTrickStep(
          stepNumber: 3,
          title: 'Solve instantly',
          description: '50% is half of 18 = 9!',
          exampleCalculation: '9',
        ),
      ],
      practiceQuestion: '4% of 75 = ?',
      practiceAnswer: '3',
      practiceOptions: ['3', '4', '5', '6'],
    ),
    const MathTrick(
      id: 'trick_div5',
      title: 'Dividing any number by 5',
      category: 'Division Tricks',
      shortDescription: 'Double the number and shift the decimal point left.',
      explanation: 'Dividing by 5 is identical to multiplying by 2 and dividing by 10.',
      whyItWorks: 'N / 5 = (2N) / 10.',
      steps: [
        MathTrickStep(
          stepNumber: 1,
          title: 'Double the number',
          description: 'Double 240 -> 480',
          exampleCalculation: '240 × 2 = 480',
        ),
        MathTrickStep(
          stepNumber: 2,
          title: 'Divide by 10',
          description: 'Shift decimal left: 48.0 -> 48!',
          exampleCalculation: '480 / 10 = 48',
        ),
      ],
      practiceQuestion: '310 / 5 = ?',
      practiceAnswer: '62',
      practiceOptions: ['62', '65', '58', '60'],
    ),
    const MathTrick(
      id: 'trick_add_lr',
      title: 'Left-to-Right Mental Addition',
      category: 'Addition Shortcuts',
      shortDescription: 'Add the largest place values first instead of carrying right-to-left.',
      explanation: 'Our brains process high-value digits first. Add tens first, then units.',
      whyItWorks: '(A + B) = (Tens A + Tens B) + (Units A + Units B).',
      steps: [
        MathTrickStep(
          stepNumber: 1,
          title: 'Add Tens',
          description: '47 + 35 -> 40 + 30 = 70',
          exampleCalculation: '40 + 30 = 70',
        ),
        MathTrickStep(
          stepNumber: 2,
          title: 'Add Units',
          description: '7 + 5 = 12',
          exampleCalculation: '7 + 5 = 12',
        ),
        MathTrickStep(
          stepNumber: 3,
          title: 'Combine totals',
          description: '70 + 12 = 82!',
          exampleCalculation: '70 + 12 = 82',
        ),
      ],
      practiceQuestion: '56 + 38 = ?',
      practiceAnswer: '94',
      practiceOptions: ['94', '92', '84', '96'],
    ),
    const MathTrick(
      id: 'trick_mul5',
      title: 'Multiplying any even number by 5',
      category: 'Mental Calculation',
      shortDescription: 'Halve the number and append 0.',
      explanation: 'N × 5 = (N / 2) × 10. For even numbers, just halve it and add a zero.',
      whyItWorks: 'Multiplication by 5 is half of multiplication by 10.',
      steps: [
        MathTrickStep(
          stepNumber: 1,
          title: 'Halve the number',
          description: 'Half of 48 is 24.',
          exampleCalculation: '48 / 2 = 24',
        ),
        MathTrickStep(
          stepNumber: 2,
          title: 'Append zero',
          description: 'Attach 0 to 24 = 240!',
          exampleCalculation: '240',
        ),
      ],
      practiceQuestion: '64 × 5 = ?',
      practiceAnswer: '320',
      practiceOptions: ['320', '340', '310', '350'],
    ),
  ];
}
