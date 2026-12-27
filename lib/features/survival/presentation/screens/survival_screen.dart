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
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isGameOver) {
      return Scaffold(
        body: MathBackground(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Neumorphic3DCard(
                    gradientColors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                    borderRadius: 30,
                    height: 90,
                    width: 90,
                    child: Icon(Icons.heart_broken_rounded, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Sudden Death Over!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.errorRed,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Final Survival Score: $_score Pts',
                    style: AppTheme.numericTextStyle.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : AppColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Questions Cleared: ${_questionCount - 1}',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : AppColors.secondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 32),

                  Neumorphic3DCard(
                    gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    borderRadius: 20,
                    height: 54,
                    onTap: () {
                      setState(() {
                        _hearts = 3;
                        _score = 0;
                        _questionCount = 0;
                        _isGameOver = false;
                      });
                      _nextQuestion();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.refresh_rounded, color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'TRY AGAIN ❤️',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Back to Games Library',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white70 : AppColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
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
        title: const Text('Sudden Death Survival 🔥'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top 3D Bar (Hearts, Timer & Score)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Neumorphic3DCard(
                  gradientColors: isDark
                      ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                      : const [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
                  borderRadius: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                              size: 26,
                            ),
                          );
                        }),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.timer_rounded,
                            size: 20,
                            color: _secondsRemaining <= 3 ? AppColors.errorRed : const Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_secondsRemaining}s',
                            style: AppTheme.numericTextStyle.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: _secondsRemaining <= 3 ? AppColors.errorRed : (isDark ? Colors.white : AppColors.darkNavy),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Score: $_score',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3D Expression Card
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Neumorphic3DCard(
                    gradientColors: const [Color(0xFFDC2626), Color(0xFFB91C1C), Color(0xFF991B1B)],
                    borderRadius: 26,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'SUDDEN DEATH • DON\'T MISS!',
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
              ),
              const SizedBox(height: 18),

              // 3D Option Grid
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      return Neumorphic3DCard(
                        gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        borderRadius: 20,
                        onTap: () => _handleAnswer(option),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
