import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/shared_widgets/math_background.dart';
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
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _nextQuestion();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Text(
                  'Solved: $_solvedCount • Untimed & Relaxed',
                  style: const TextStyle(color: AppColors.secondaryText, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Expression Card
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _currentQuestion.expression,
                          textAlign: TextAlign.center,
                          style: AppTheme.numericTextStyle.copyWith(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Options
                Expanded(
                  flex: 4,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _currentQuestion.options.length,
                    itemBuilder: (context, idx) {
                      final option = _currentQuestion.options[idx];
                      final isSelected = _selectedOption == option;
                      final isCorrect = option == _currentQuestion.correctAnswer;

                      Color btnColor = Theme.of(context).cardTheme.color!;
                      if (isSelected) {
                        btnColor = isCorrect ? AppColors.successGreen : AppColors.errorRed;
                      }

                      return Material(
                        color: btnColor,
                        borderRadius: BorderRadius.circular(16),
                        elevation: 1,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _handleOption(option),
                          child: Container(
                            alignment: Alignment.center,
                            child: Text(
                              option,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                            ),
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
