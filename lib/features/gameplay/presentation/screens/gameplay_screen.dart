import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/models/quiz_result.dart';
import '../../../../core/models/rank_system.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/app_snack_bar.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/numeric_keypad.dart';
import '../widgets/pause_dialog.dart';

class GameplayScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? gameArgs;

  const GameplayScreen({
    super.key,
    this.gameArgs,
  });

  @override
  ConsumerState<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends ConsumerState<GameplayScreen> {
  late String _mode;
  late String _topic;
  late String _difficulty;
  late int _questionCount;
  late int _timeLimitSeconds;
  AdventureLevel? _adventureLevel;

  List<MathQuestion> _questions = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  int _secondsRemaining = 60;
  int _totalTimeTaken = 0;
  Timer? _timer;

  String? _selectedOption;
  String _typedInput = '';
  bool _isAnswerChecked = false;
  bool _isAnswerCorrect = false;
  bool _isNumericMode = false;

  final List<MistakeRecord> _mistakes = [];

  @override
  void initState() {
    super.initState();
    _initializeGameSetup();
  }

  void _initializeGameSetup() {
    _timer?.cancel();

    final args = widget.gameArgs ?? {};

    _mode = args['mode'] as String? ?? 'practice';
    _adventureLevel = args['level'] as AdventureLevel?;

    if (_adventureLevel != null) {
      _topic = _adventureLevel!.topic;
      _difficulty = 'Medium';
      _questionCount = _adventureLevel!.questionCount;
      _timeLimitSeconds = _adventureLevel!.timeLimitSeconds;
    } else {
      _topic = args['topic'] as String? ?? 'Addition';
      _difficulty = args['difficulty'] as String? ?? 'Medium';
      _questionCount = args['questionCount'] as int? ?? 10;
      _timeLimitSeconds = args['timeLimit'] as int? ?? 60;
      _isNumericMode = args['useKeypad'] as bool? ?? false;
    }

    final tableNum = args['tableNumber'] as int?;

    _questions = MathQuestionEngine.generateQuestions(
      topic: _topic,
      difficulty: _difficulty,
      count: _questionCount,
      tableNumber: tableNum,
    );

    setState(() {
      _currentIndex = 0;
      _correctCount = 0;
      _totalTimeTaken = 0;
      _secondsRemaining = _timeLimitSeconds;
      _selectedOption = null;
      _typedInput = '';
      _isAnswerChecked = false;
      _isAnswerCorrect = false;
      _mistakes.clear();
    });

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
          _totalTimeTaken++;
        });
      } else {
        _timer?.cancel();
        _finishGame();
      }
    });
  }

  void _submitAnswer(String answer) {
    if (_isAnswerChecked) return;

    final question = _questions[_currentIndex];
    final isCorrect = answer.trim() == question.correctAnswer.trim();

    setState(() {
      _selectedOption = answer;
      _isAnswerChecked = true;
      _isAnswerCorrect = isCorrect;
    });

    if (isCorrect) {
      _correctCount++;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _nextQuestion();
      });
    } else {
      _mistakes.add(MistakeRecord(
        question: question,
        userAnswer: answer.isEmpty ? 'Time Out' : answer,
        correctAnswer: question.correctAnswer,
      ));
      _showIncorrectFeedback(question);
    }
  }

  void _showIncorrectFeedback(MathQuestion question) {
    _timer?.cancel();

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Container(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            _startTimer();
                            _nextQuestion();
                          },
                          child: Icon(Icons.cancel_rounded, color: AppColors.errorRed, size: 28.r),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Incorrect Answer',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.bold,
                                fontSize: 18.sp,
                              ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: AppColors.secondaryText, size: 24.r),
                      tooltip: 'Close and Next Question',
                      onPressed: () {
                        Navigator.pop(context);
                        _startTimer();
                        _nextQuestion();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'Correct Answer: ${question.correctAnswer}',
                    style: AppTheme.numericTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.errorRed,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'EXPLANATION:',
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.secondaryText),
                ),
                SizedBox(height: 4.h),
                Text(
                  question.explanation,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13.sp),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _startTimer();
                      _nextQuestion();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                    ),
                    child: Text('Got it! Next Question', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5.sp)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _typedInput = '';
        _isAnswerChecked = false;
      });
    } else {
      _timer?.cancel();
      _finishGame();
    }
  }

  void _finishGame() {
    final result = QuizResult(
      totalQuestions: _questions.length,
      correctCount: _correctCount,
      timeTakenSeconds: _totalTimeTaken,
      mistakes: _mistakes,
    );

    final notifier = ref.read(userProvider.notifier);
    notifier.recordQuizSession(
      questionsCount: _questions.length,
      correctCount: _correctCount,
      totalTimeSeconds: _totalTimeTaken.toDouble(),
    );

    int stars = 0;
    final acc = result.accuracyPercentage;
    if (acc >= 95.0) {
      stars = 3;
    } else if (acc >= 85.0) {
      stars = 2;
    } else if (acc >= 70.0) {
      stars = 1;
    }

    bool wasPromoted = false;
    RankInfo? newRank;

    if (_adventureLevel != null && stars > 0) {
      final currentLevelNum = _adventureLevel!.levelNumber;
      final currentRank = RankSystem.getRankForLevel(currentLevelNum);

      notifier.completeLevelWithStars(_adventureLevel!.id, stars);

      final nextRank = RankSystem.getRankForLevel(currentLevelNum + 1);
      if (currentLevelNum == currentRank.endLevel && nextRank.rankNumber != currentRank.rankNumber) {
        wasPromoted = true;
        newRank = nextRank;
      }
    }

    context.pushReplacement('/gameplay/results', extra: {
      'result': result,
      'level': _adventureLevel,
      'mode': _mode,
      'topic': _topic,
      'stars': stars,
      'wasPromoted': wasPromoted,
      'newRank': newRank,
    });
  }

  void _pauseGame() {
    _timer?.cancel();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PauseDialog(
        onResume: () {
          _startTimer();
        },
        onRestart: () {
          _initializeGameSetup();
        },
        onQuit: () {
          context.pop();
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentQ = _questions[_currentIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _pauseGame();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20.r),
            onPressed: _pauseGame,
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer_outlined, size: 18.r, color: AppColors.secondaryText),
              SizedBox(width: 6.w),
              Text(
                '${_secondsRemaining}s',
                style: AppTheme.numericTextStyle.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: _secondsRemaining < 10 ? AppColors.errorRed : null,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isNumericMode ? Icons.grid_view_rounded : Icons.dialpad_rounded,
                color: AppColors.primaryBlue,
                size: 22.r,
              ),
              tooltip: 'Switch Input Mode',
              onPressed: () {
                setState(() {
                  _isNumericMode = !_isNumericMode;
                  _typedInput = '';
                });
              },
            ),
            SizedBox(width: 4.w),
          ],
        ),
        body: MathBackground(
          child: SafeArea(
            child: Column(
              children: [
                // Top Progress Bar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6.r),
                          child: LinearProgressIndicator(
                            value: (_currentIndex + 1) / _questions.length,
                            minHeight: 8.h,
                            backgroundColor: AppColors.lightBorder,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        '${_currentIndex + 1}/${_questions.length}',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),

                // Center Math Expression Card
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    padding: EdgeInsets.all(20.r),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(28.r),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        width: 1.5.w,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                          blurRadius: 14.r,
                          offset: Offset(0, 6.h),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            currentQ.topic.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            currentQ.expression,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 38.sp,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : AppColors.darkNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 14.h),

                // Input Section (3D MCQ Options - Sleek 2.1 aspect ratio)
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: currentQ.inputType == QuestionInputType.trueFalse
                        ? _buildTrueFalseOptions(currentQ)
                        : (_isNumericMode
                            ? NumericKeypad(
                                currentInput: _typedInput,
                                onKeyPress: (char) {
                                  if (_typedInput.length < 5) {
                                    setState(() {
                                      _typedInput += char;
                                    });
                                  }
                                },
                                onDelete: () {
                                  if (_typedInput.isNotEmpty) {
                                    setState(() {
                                      _typedInput = _typedInput.substring(0, _typedInput.length - 1);
                                    });
                                  }
                                },
                                onSubmit: () {
                                  if (_typedInput.isNotEmpty) {
                                    _submitAnswer(_typedInput);
                                  } else {
                                    AppSnackBar.show(
                                      context,
                                      message: 'Please enter a number first!',
                                      type: SnackBarType.warning,
                                    );
                                  }
                                },
                              )
                            : _buildMcqOptions(currentQ)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMcqOptions(MathQuestion question) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.1,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
      ),
      itemCount: question.options.length,
      itemBuilder: (context, index) {
        final option = question.options[index];
        final isSelected = _selectedOption == option;

        Color cardColor = AppColors.get3DColor(index);
        if (_isAnswerChecked && isSelected) {
          cardColor = _isAnswerCorrect ? AppColors.successGreen : AppColors.errorRed;
        }

        return Neumorphic3DCard(
          baseColor: cardColor,
          borderRadius: 22.r,
          onTap: () => _submitAnswer(option),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: const [
                    Shadow(
                      color: Colors.black54,
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrueFalseOptions(MathQuestion question) {
    return Center(
      child: SizedBox(
        height: 72.h,
        child: Row(
          children: [
            Expanded(
              child: Neumorphic3DCard(
                baseColor: AppColors.successGreen,
                borderRadius: 22.r,
                onTap: () => _submitAnswer('True'),
                child: Center(
                  child: Text(
                    'TRUE',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Neumorphic3DCard(
                baseColor: AppColors.errorRed,
                borderRadius: 22.r,
                onTap: () => _submitAnswer('False'),
                child: Center(
                  child: Text(
                    'FALSE',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
