import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

class ZenScreen extends StatefulWidget {
  const ZenScreen({super.key});

  @override
  State<ZenScreen> createState() => _ZenScreenState();
}

class _ZenScreenState extends State<ZenScreen> {
  late MathQuestion _currentQuestion;
  int _solvedCount = 0;
  String? _selectedOption;

  @override
  void initState() {
    super.initState();
    _nextQuestion();
  }

  void _nextQuestion() {
    final list = MathQuestionEngine.generateQuestions(
      topic: 'Mixed Maths',
      difficulty: 'Easy',
      count: 1,
    );
    setState(() {
      _currentQuestion = list.first;
      _selectedOption = null;
    });
  }

  void _handleOption(String option) {
    setState(() {
      _selectedOption = option;
    });

    if (option == _currentQuestion.correctAnswer) {
      _solvedCount++;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _nextQuestion();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Zen Relaxed Mode 🍃'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              children: [
                // 3D Stat Header Pill
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF059669), Color(0xFF10B981)],
                  borderRadius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.spa_rounded, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'UNTIMED & RELAXED',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Solved: $_solvedCount',
                          style: AppTheme.numericTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3D Neumorphic Expression Card
                Expanded(
                  flex: 3,
                  child: Neumorphic3DCard(
                    gradientColors: const [Color(0xFF0F766E), Color(0xFF0D9488), Color(0xFF14B8A6)],
                    borderRadius: 26,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'SOLVE AT YOUR OWN PACE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _currentQuestion.expression,
                          textAlign: TextAlign.center,
                          style: AppTheme.numericTextStyle.copyWith(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: const [
                              Shadow(
                                color: Colors.black38,
                                offset: Offset(0, 3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // 3D Neumorphic Option Grid
                Expanded(
                  flex: 4,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.1,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: _currentQuestion.options.length,
                    itemBuilder: (context, idx) {
                      final option = _currentQuestion.options[idx];
                      final isSelected = _selectedOption == option;
                      final isCorrect = option == _currentQuestion.correctAnswer;

                      List<Color> optionColors = isDark
                          ? const [Color(0xFF334155), Color(0xFF1E293B)]
                          : const [Color(0xFF3B82F6), Color(0xFF1D4ED8)];

                      if (isSelected) {
                        optionColors = isCorrect
                            ? const [Color(0xFF10B981), Color(0xFF059669)]
                            : const [Color(0xFFEF4444), Color(0xFFDC2626)];
                      }

                      return Neumorphic3DCard(
                        gradientColors: optionColors,
                        borderRadius: 20,
                        onTap: () => _handleOption(option),
                        child: Text(
                          option,
                          style: AppTheme.numericTextStyle.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: const [
                              Shadow(color: Colors.black38, offset: Offset(0, 1.5), blurRadius: 3),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
