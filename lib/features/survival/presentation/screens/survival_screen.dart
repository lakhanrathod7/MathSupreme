import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
              padding: EdgeInsets.all(24.r),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Neumorphic3DCard(
                    gradientColors: const [Color(0xFFEF4444), Color(0xFFDC2626)],
                    borderRadius: 30.r,
                    height: 90.r,
                    width: 90.r,
                    child: Icon(Icons.heart_broken_rounded, size: 50.r, color: Colors.white),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Sudden Death Over!',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.errorRed,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Final Survival Score: $_score Pts',
                    style: AppTheme.numericTextStyle.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : AppColors.darkNavy,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Questions Cleared: ${_questionCount - 1}',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : AppColors.secondaryText,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 32.h),

                  Neumorphic3DCard(
                    gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    borderRadius: 20.r,
                    height: 54.h,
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
                      children: [
                        Icon(Icons.refresh_rounded, color: Colors.white, size: 24.r),
                        SizedBox(width: 8.w),
                        Text(
                          'TRY AGAIN ❤️',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Back to Games Library',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.sp,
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
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Neumorphic3DCard(
                  gradientColors: isDark
                      ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                      : const [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
                  borderRadius: 20.r,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(3, (idx) {
                          return Padding(
                            padding: EdgeInsets.only(right: 4.w),
                            child: Icon(
                              idx < _hearts ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: AppColors.errorRed,
                              size: 24.r,
                            ),
                          );
                        }),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.timer_rounded,
                            size: 18.r,
                            color: _secondsRemaining <= 3 ? AppColors.errorRed : const Color(0xFFF59E0B),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${_secondsRemaining}s',
                            style: AppTheme.numericTextStyle.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 16.sp,
                              color: _secondsRemaining <= 3 ? AppColors.errorRed : (isDark ? Colors.white : AppColors.darkNavy),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Score: $_score',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 15.5.sp,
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
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Neumorphic3DCard(
                    gradientColors: const [Color(0xFFDC2626), Color(0xFFB91C1C), Color(0xFF991B1B)],
                    borderRadius: 26.r,
                    padding: EdgeInsets.all(20.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'SUDDEN DEATH • DON\'T MISS!',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _currentQuestion.expression,
                            textAlign: TextAlign.center,
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 38.sp,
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
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 18.h),

              // 3D Option Grid
              Expanded(
                flex: 4,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.1,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                    ),
                    itemCount: _currentQuestion.options.length,
                    itemBuilder: (context, idx) {
                      final option = _currentQuestion.options[idx];
                      return Neumorphic3DCard(
                        gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        borderRadius: 20.r,
                        onTap: () => _handleAnswer(option),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              option,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: const [
                                  Shadow(color: Colors.black38, offset: Offset(0, 1.5), blurRadius: 3),
                                ],
                              ),
                            ),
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
