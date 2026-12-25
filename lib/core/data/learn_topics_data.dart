import 'package:flutter/material.dart';
import '../models/math_topic.dart';

class LearnTopicsData {
  LearnTopicsData._();

  static final List<MathTopic> topics = [
    const MathTopic(
      id: 'topic_tables',
      name: 'Multiplication Tables (1–20)',
      description: 'Memorize and instantly recall times tables from 1 to 20.',
      icon: Icons.grid_on_rounded,
      accentColor: Color(0xFF2563EB),
      totalLessons: 5,
      concepts: [
        'Multiplication is repeated addition.',
        'Commutative property: A × B = B × A.',
        'Multiplying by 10 shifts digits one place left.',
        'Even times tables always end in 0, 2, 4, 6, 8.',
      ],
      lessons: [
        MathLesson(
          id: 'l_tbl_1',
          title: 'Tables 1 to 5 Basics',
          content: 'Master fundamental times tables. Memorize patterns like 5s ending in 0 or 5.',
          formula: 'a × b = c',
          examples: ['3 × 4 = 12', '5 × 7 = 35', '4 × 8 = 32'],
        ),
        MathLesson(
          id: 'l_tbl_2',
          title: 'Tables 6 to 10 Mastery',
          content: 'Use double rules for 6 (double 3 times) and 8 (double 4 times).',
          formula: '8 × n = 2 × (4 × n)',
          examples: ['7 × 8 = 56', '9 × 6 = 54', '8 × 9 = 72'],
        ),
        MathLesson(
          id: 'l_tbl_3',
          title: 'Tables 11 to 15 Shortcuts',
          content: 'For 11s: Add the digits for middle digit (e.g. 11 × 14 = 154).',
          formula: '11 × (ab) = a(a+b)b',
          examples: ['12 × 12 = 144', '13 × 5 = 65', '14 × 6 = 84'],
        ),
        MathLesson(
          id: 'l_tbl_4',
          title: 'Tables 16 to 20 Advanced',
          content: 'Break down large numbers: 16 × 7 = (10 × 7) + (6 × 7) = 70 + 42 = 112.',
          formula: '(10 + a) × b = 10b + ab',
          examples: ['16 × 7 = 112', '18 × 6 = 108', '19 × 4 = 76'],
        ),
        MathLesson(
          id: 'l_tbl_5',
          title: 'Rapid Recall Drills',
          content: 'Test instant recall speed across all tables 1–20.',
          formula: 'Speed = Recall - Delay',
          examples: ['17 × 8 = 136', '19 × 9 = 171', '18 × 7 = 126'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_addition',
      name: 'Addition',
      description: 'Single-digit to multi-digit mental addition strategies.',
      icon: Icons.add_circle_outline,
      accentColor: Color(0xFF16A34A),
      totalLessons: 4,
      concepts: [
        'Grouping to 10 make addition fast (7 + 3 = 10).',
        'Break numbers into Tens and Units (47 + 35 = (40+30) + (7+5)).',
        'Commutative property: a + b = b + a.',
      ],
      lessons: [
        MathLesson(
          id: 'l_add_1',
          title: 'Making Tens Strategy',
          content: 'Combine units to make nearest 10 for rapid mental sums.',
          formula: 'a + b = (a + x) + (b - x)',
          examples: ['38 + 7 = 38 + 2 + 5 = 45', '49 + 16 = 50 + 15 = 65'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_subtraction',
      name: 'Subtraction',
      description: 'Quick mental subtraction, complement method, and borrowing.',
      icon: Icons.remove_circle_outline,
      accentColor: Color(0xFFDC2626),
      totalLessons: 4,
      concepts: [
        'Subtracting by adding up (Distance on number line).',
        'Using 100s complements: 100 - 37 = (99 - 37) + 1 = 63.',
      ],
      lessons: [
        MathLesson(
          id: 'l_sub_1',
          title: 'Complement Method',
          content: 'Subtract from powers of 10 easily by subtracting digits from 9 and last digit from 10.',
          formula: '100 - AB = (9-A)(10-B)',
          examples: ['100 - 43 = 57', '1000 - 346 = 654'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_multiplication',
      name: 'Multiplication',
      description: 'Cross-multiplication, squaring tricks, and distributive expansion.',
      icon: Icons.close_rounded,
      accentColor: Color(0xFF9333EA),
      totalLessons: 4,
      concepts: [
        'Distributive Law: a × (b + c) = ab + ac.',
        'Multiplying by 5: Half the number and add zero.',
        'Multiplying by 25: Quarter the number and add two zeros.',
      ],
      lessons: [
        MathLesson(
          id: 'l_mul_1',
          title: 'Multiply by 5, 25, 50',
          content: 'Use base 10 shifts to replace hard multiplication with simple division.',
          formula: 'N × 5 = (N / 2) × 10',
          examples: ['48 × 5 = 24 × 10 = 240', '64 × 25 = 16 × 100 = 1600'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_division',
      name: 'Division',
      description: 'Fast long division, estimating quotients, and remainder tricks.',
      icon: Icons.percent,
      accentColor: Color(0xFFEA580C),
      totalLessons: 4,
      concepts: [
        'Division is inverse multiplication.',
        'Dividing by 5: Double the number and divide by 10.',
      ],
      lessons: [
        MathLesson(
          id: 'l_div_1',
          title: 'Division by 5 & 25',
          content: 'Double the dividend and move the decimal left.',
          formula: 'N / 5 = (N × 2) / 10',
          examples: ['140 / 5 = 280 / 10 = 28', '320 / 5 = 64'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_percentage',
      name: 'Percentage',
      description: 'Calculate 1%, 10%, 25%, 50% instantly mentally.',
      icon: Icons.pie_chart_outline,
      accentColor: Color(0xFF0284C7),
      totalLessons: 4,
      concepts: [
        'x% of y is equal to y% of x (16% of 50 = 50% of 16 = 8).',
        '10% = divide by 10, 1% = divide by 100.',
      ],
      lessons: [
        MathLesson(
          id: 'l_pct_1',
          title: 'The Reversible Percentage Trick',
          content: 'X% of Y = Y% of X. Swap numbers when one is easy to work with!',
          formula: 'x% × y = y% × x',
          examples: ['4% of 75 = 75% of 4 = 3', '18% of 50 = 50% of 18 = 9'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_fractions',
      name: 'Fractions',
      description: 'Addition, subtraction, butterfly method, and simplifying fractions.',
      icon: Icons.square_foot_rounded,
      accentColor: Color(0xFFD97706),
      totalLessons: 3,
      concepts: [
        'Butterfly Method for adding fractions: (a/b) + (c/d) = (ad + bc) / bd.',
      ],
      lessons: [
        MathLesson(
          id: 'l_frac_1',
          title: 'Butterfly Fraction Addition',
          content: 'Cross multiply numerators with denominators, sum them, and multiply denominators.',
          formula: 'a/b + c/d = (ad + bc)/bd',
          examples: ['1/3 + 1/4 = (4+3)/12 = 7/12'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_decimals',
      name: 'Decimals',
      description: 'Decimal alignment, mental multiplication, and shifting decimals.',
      icon: Icons.more_horiz_rounded,
      accentColor: Color(0xFF059669),
      totalLessons: 3,
      concepts: [
        'Count total decimal places when multiplying.',
      ],
      lessons: [
        MathLesson(
          id: 'l_dec_1',
          title: 'Decimal Multiplication',
          content: 'Multiply ignoring decimal points, then count total decimal places.',
          formula: '0.a × 0.b = (a × b) / 100',
          examples: ['0.4 × 0.2 = 0.08', '1.2 × 0.3 = 0.36'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_squares',
      name: 'Squares & Cubes',
      description: 'Square numbers ending in 5, algebraic identity squaring.',
      icon: Icons.filter_3_rounded,
      accentColor: Color(0xFF7C3AED),
      totalLessons: 4,
      concepts: [
        'Square of number ending in 5: N5² = N × (N + 1) followed by 25.',
      ],
      lessons: [
        MathLesson(
          id: 'l_sq_1',
          title: 'Squaring Numbers Ending in 5',
          content: 'Multiply the tens digit by (tens digit + 1) and attach 25 at the end.',
          formula: '(10n + 5)² = 100n(n+1) + 25',
          examples: ['35² = (3×4)25 = 1225', '75² = (7×8)25 = 5625'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_squareroots',
      name: 'Square Roots',
      description: 'Estimate square roots mentally and identify perfect squares.',
      icon: Icons.functions_rounded,
      accentColor: Color(0xFF2563EB),
      totalLessons: 3,
      concepts: [
        'Perfect square end digits: 1, 4, 5, 6, 9, 0.',
      ],
      lessons: [
        MathLesson(
          id: 'l_sqr_1',
          title: 'Finding Square Roots of Perfect Squares',
          content: 'Look at the last digit and bound between multiples of 10.',
          formula: '√X ≈ Nearest Square',
          examples: ['√1225 = 35', '√2025 = 45'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_numbersystem',
      name: 'Number System',
      description: 'Prime numbers, composite, odd, even, and place values.',
      icon: Icons.format_list_numbered_rounded,
      accentColor: Color(0xFF4F46E5),
      totalLessons: 3,
      concepts: [
        'Prime numbers have exactly 2 factors: 1 and itself.',
      ],
      lessons: [
        MathLesson(
          id: 'l_num_1',
          title: 'Primes & Composites',
          content: 'Learn prime numbers up to 100: 2, 3, 5, 7, 11, 13, 17, 19, 23, 29...',
          formula: 'Prime Factors',
          examples: ['29 is Prime', '42 = 2 × 3 × 7'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_factors',
      name: 'Factors & Multiples',
      description: 'LCM, HCF (GCD), prime factorization tricks.',
      icon: Icons.account_tree_rounded,
      accentColor: Color(0xFF0891B2),
      totalLessons: 3,
      concepts: [
        'LCM × HCF = Product of two numbers (A × B).',
      ],
      lessons: [
        MathLesson(
          id: 'l_fac_1',
          title: 'HCF and LCM Short Method',
          content: 'Find highest common factor quickly using difference method.',
          formula: 'HCF(a, b) = HCF(a - b, b)',
          examples: ['HCF of 24 and 36 is 12', 'LCM of 12 and 15 is 60'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_divisibility',
      name: 'Divisibility Rules',
      description: 'Instant tests for divisibility by 2, 3, 4, 5, 6, 8, 9, 11.',
      icon: Icons.rule_rounded,
      accentColor: Color(0xFF16A34A),
      totalLessons: 4,
      concepts: [
        'Divisible by 3/9: Sum of digits is divisible by 3/9.',
        'Divisible by 4: Last 2 digits are divisible by 4.',
        'Divisible by 11: Difference of alternating digit sums is 0 or multiple of 11.',
      ],
      lessons: [
        MathLesson(
          id: 'l_divr_1',
          title: 'Rules for 3, 9 and 11',
          content: 'Sum digit shortcuts make large division checks instant.',
          formula: 'Sum of Digits / 9',
          examples: ['459: 4+5+9 = 18 (Divisible by 9)', '1331: (1+3)-(3+1) = 0 (Divisible by 11)'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_approximation',
      name: 'Approximation',
      description: 'Rounding numbers, fast estimation, and order of magnitude.',
      icon: Icons.calculate_rounded,
      accentColor: Color(0xFF65A30D),
      totalLessons: 3,
      concepts: [
        'Round to nearest 10 or 100 before estimating long equations.',
      ],
      lessons: [
        MathLesson(
          id: 'l_app_1',
          title: 'Rapid Estimation in Tests',
          content: 'Replace complex values with benchmark numbers (498 × 19 ≈ 500 × 20 = 10,000).',
          formula: 'A × B ≈ A_round × B_round',
          examples: ['498 × 19 ≈ 10,000', '79 + 121 ≈ 200'],
        ),
      ],
    ),
    const MathTopic(
      id: 'topic_mentalmath',
      name: 'Mental Maths',
      description: 'Combine rapid mental arithmetic strategies under time pressure.',
      icon: Icons.psychology_rounded,
      accentColor: Color(0xFFF59E0B),
      totalLessons: 5,
      concepts: [
        'Visualize equations left-to-right rather than right-to-left.',
        'Keep running totals in memory.',
      ],
      lessons: [
        MathLesson(
          id: 'l_mm_1',
          title: 'Left-to-Right Mental Arithmetic',
          content: 'Calculate high-place values first for rapid decision making.',
          formula: '456 + 231 = 400+200 + 50+30 + 6+1',
          examples: ['345 + 243 = 588', '67 - 24 = 43'],
        ),
      ],
    ),
  ];
}
