import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/models/math_skill_type.dart';
import '../../../../core/models/quiz_result.dart';
import '../../../../core/models/rank_system.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/numeric_keypad.dart';
import '../widgets/pause_dialog.dart';

class GameplayScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> gameArgs;

  const GameplayScreen({
    super.key,
    required this.gameArgs,
  });

  @override
  ConsumerState<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends ConsumerState<GameplayScreen> {
  late List<MathQuestion> _questions;
  int _currentIndex = 0;
  int _correctCount = 0;
  int _secondsRemaining = 60;
  int _totalTimeTaken = 0;
  Timer? _timer;

  bool _isNumericMode = false;

  String _typedInput = '';
  String? _selectedOption;
  bool _isAnswerChecked = false;
  bool _isAnswerCorrect = false;

  final List<MistakeRecord> _mistakes = [];

  AdventureLevel? _adventureLevel;
  String _mode = 'practice';
  String _topic = 'Addition';
  int? _tableNumber;

  @override
  void initState() {
    super.initState();
    _parseArgs();
    _initQuestions();
    _startTimer();
  }

  void _parseArgs() {
    _mode = widget.gameArgs['mode'] ?? 'practice';
    _tableNumber = widget.gameArgs['tableNumber'] as int?;
    if (_mode == 'adventure' && widget.gameArgs['level'] != null) {
      _adventureLevel = widget.gameArgs['level'] as AdventureLevel;
      _topic = _adventureLevel!.topic;
      _secondsRemaining = _adventureLevel!.timeLimitSeconds;
    } else if (widget.gameArgs['topic'] != null) {
      _topic = widget.gameArgs['topic'] as String;
      _secondsRemaining = _mode == 'timed' ? 60 : 120;
    } else if (_mode == 'daily') {
      _topic = 'Mixed Mental Maths';
      _secondsRemaining = 60;
    }
  }

  void _initQuestions() {
    final user = ref.read(userProvider);
    final count = _adventureLevel?.questionCount ?? 10;
    final diff = _adventureLevel?.difficulty ?? 'Medium';

    if (_mode == 'adventure' && _adventureLevel != null) {
      // Build adaptive weights map from user's skill performances
      final Map<MathSkillType, double> weights = {};
      user.skillPerformances.forEach((skill, perf) {
        double weight = 1.0 + ((100 - perf.accuracyPercentage) / 20);
        weights[skill] = weight;
      });

      _questions = MathQuestionEngine.generateMixedAdventureQuestions(
        skillsPool: _adventureLevel!.skillsPool,
        difficulty: diff,
        count: count,
        adaptiveSkillWeights: weights,
      );
    } else {
      _questions = MathQuestionEngine.generateQuestions(
        topic: _topic,
        difficulty: diff,
        count: count,
        tableNumber: _tableNumber,
      );
    }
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

  void _pauseGame() {
    _timer?.cancel();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PauseDialog(
        onResume: () => _startTimer(),
        onRestart: () {
          setState(() {
            _currentIndex = 0;
            _correctCount = 0;
            _mistakes.clear();
            _secondsRemaining = _adventureLevel?.timeLimitSeconds ?? 60;
            _totalTimeTaken = 0;
            _typedInput = '';
            _selectedOption = null;
            _isAnswerChecked = false;
          });
          _startTimer();
        },
        onQuit: () => context.pop(),
      ),
    );
  }

  void _submitAnswer(String answer) {
    if (_isAnswerChecked) return;

    final currentQ = _questions[_currentIndex];
    final isCorrect = answer.trim() == currentQ.correctAnswer.trim();

    setState(() {
      _selectedOption = answer;
      _isAnswerChecked = true;
      _isAnswerCorrect = isCorrect;
    });

    final notifier = ref.read(userProvider.notifier);
    final skill = _getSkillForTopic(currentQ.topic);
    notifier.recordSkillAttempt(
      skill,
      isCorrect,
      5.0,
      mistakeDetail: isCorrect ? null : '${currentQ.expression} (Selected $answer, Correct ${currentQ.correctAnswer})',
    );

    if (isCorrect) {
      _correctCount++;
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) _nextQuestion();
      });
    } else {
      _mistakes.add(MistakeRecord(
        question: currentQ,
        userAnswer: answer,
        correctAnswer: currentQ.correctAnswer,
      ));
      _showExplanationSheet(currentQ);
    }
  }

  MathSkillType _getSkillForTopic(String topic) {
    final t = topic.toLowerCase();
    if (t.contains('addition') || t.contains('subtraction')) return MathSkillType.additionSubtraction;
    if (t.contains('multiplication') || t.contains('division')) return MathSkillType.multiplicationDivision;
    if (t.contains('table')) return MathSkillType.multiplicationTables;
    if (t.contains('square root')) return MathSkillType.squareRoots;
    if (t.contains('square')) return MathSkillType.squares;
    if (t.contains('percentage')) return MathSkillType.percentages;
    if (t.contains('fraction') || t.contains('decimal')) return MathSkillType.fractionsDecimals;
    if (t.contains('missing')) return MathSkillType.missingNumbers;
    if (t.contains('bodmas')) return MathSkillType.bodmas;
    if (t.contains('ratio')) return MathSkillType.ratiosProportions;
    if (t.contains('average')) return MathSkillType.averages;
    if (t.contains('power')) return MathSkillType.powersExponents;
    return MathSkillType.mentalShortcuts;
  }

  void _showExplanationSheet(MathQuestion question) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.cancel_rounded, color: AppColors.errorRed, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    'Incorrect Answer',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.errorRed,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorRed.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Correct Answer: ${question.correctAnswer}',
                  style: AppTheme.numericTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.errorRed,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'EXPLANATION:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 4),
              Text(
                question.explanation,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _nextQuestion();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Got it! Next Question', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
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

      // Check if completing this level promotes the player to a new rank!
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

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentQ = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _pauseGame,
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timer_outlined, size: 18, color: AppColors.secondaryText),
            const SizedBox(width: 6),
            Text(
              '${_secondsRemaining}s',
              style: AppTheme.numericTextStyle.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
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
            ),
            tooltip: 'Switch Input Mode',
            onPressed: () {
              setState(() {
                _isNumericMode = !_isNumericMode;
                _typedInput = '';
              });
            },
          ),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top Progress Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (_currentIndex + 1) / _questions.length,
                          minHeight: 8,
                          backgroundColor: AppColors.lightBorder,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_currentIndex + 1}/${_questions.length}',
                      style: AppTheme.numericTextStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Center Math Expression Card
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          currentQ.topic.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBlue,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        currentQ.expression,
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

              // Input Section
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
    );
  }

  Widget _buildMcqOptions(MathQuestion question) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: question.options.length,
      itemBuilder: (context, index) {
        final option = question.options[index];
        final isSelected = _selectedOption == option;

        Color btnColor = Theme.of(context).cardTheme.color!;
        Color textColor = Theme.of(context).textTheme.bodyLarge!.color!;

        if (_isAnswerChecked && isSelected) {
          btnColor = _isAnswerCorrect ? AppColors.successGreen : AppColors.errorRed;
          textColor = Colors.white;
        }

        return Material(
          color: btnColor,
          borderRadius: BorderRadius.circular(16),
          elevation: 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _submitAnswer(option),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(8),
              child: Text(
                option,
                style: AppTheme.numericTextStyle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrueFalseOptions(MathQuestion question) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => _submitAnswer('True'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successGreen,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('TRUE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _submitAnswer('False'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('FALSE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
