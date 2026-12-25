import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class SurvivalScreen extends ConsumerStatefulWidget {
  const SurvivalScreen({super.key});

  @override
  ConsumerState<SurvivalScreen> createState() => _SurvivalScreenState();
}

class _SurvivalScreenState extends ConsumerState<SurvivalScreen> {
  int _hearts = 3;
  int _score = 0;
  int _questionCount = 0;

  late MathQuestion _currentQuestion;
  int _secondsRemaining = 10;
  Timer? _timer;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _nextQuestion();
  }

  void _nextQuestion() {
    if (_hearts <= 0) {
      _endGame();
      return;
    }

    _questionCount++;
    String diff = _questionCount > 20 ? 'Hard' : (_questionCount > 10 ? 'Medium' : 'Easy');

    final qList = MathQuestionEngine.generateQuestions(
      topic: 'Mixed Maths',
      difficulty: diff,
      count: 1,
    );

    setState(() {
      _currentQuestion = qList.first;
      _secondsRemaining = max(5, 12 - (_questionCount ~/ 5));
    });

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _timer?.cancel();
        _handleMistake();
      }
    });
  }

  void _handleMistake() {
    setState(() {
      _hearts--;
    });

    if (_hearts <= 0) {
      _endGame();
    } else {
      _nextQuestion();
    }
  }

  void _handleAnswer(String answer) {
    _timer?.cancel();
    if (answer.trim() == _currentQuestion.correctAnswer.trim()) {
      setState(() {
        _score += 10;
      });
      _nextQuestion();
    } else {
      _handleMistake();
    }
  }

  void _endGame() {
    _timer?.cancel();
    setState(() {
      _isGameOver = true;
    });

    final storage = ref.read(localStorageServiceProvider);
    storage.setGameHighScore('game_survival', _score);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isGameOver) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite_border_rounded, size: 72, color: AppColors.errorRed),
                const SizedBox(height: 16),
                Text(
                  'Game Over',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.errorRed,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Final Survival Score: $_score Pts',
                  style: AppTheme.numericTextStyle.copyWith(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Questions Answered: ${_questionCount - 1}',
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _hearts = 3;
                        _score = 0;
                        _questionCount = 0;
                        _isGameOver = false;
                      });
                      _nextQuestion();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Try Again ❤️', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Sudden Death Survival'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar (Hearts & Score)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(3, (idx) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            idx < _hearts ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: AppColors.errorRed,
                            size: 28,
                          ),
                        );
                      }),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 18, color: AppColors.secondaryText),
                        const SizedBox(width: 4),
                        Text(
                          '${_secondsRemaining}s',
                          style: AppTheme.numericTextStyle.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: _secondsRemaining <= 3 ? AppColors.errorRed : null,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Score: $_score',
                      style: AppTheme.numericTextStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),

              // Expression Card
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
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
                          fontSize: 40,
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      return ElevatedButton(
                        onPressed: () => _handleAnswer(option),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(
                          option,
                          style: AppTheme.numericTextStyle.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
