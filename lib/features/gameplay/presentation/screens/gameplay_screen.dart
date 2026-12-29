import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/adventure_data.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/models/math_skill_type.dart';
import '../../../../core/models/quiz_result.dart';
import '../../../../core/models/rank_system.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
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
    final completedCount = user.completedLevelIds.length;
    final currentLevelNum = completedCount + 1;
    final currentLevel = AdventureData.getLevel(currentLevelNum);

    final count = _adventureLevel?.questionCount ?? 10;
    final diff = _adventureLevel?.difficulty ?? currentLevel.difficulty;

    if (_mode == 'adventure' && _adventureLevel != null) {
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
    } else if (_mode == 'practice') {
      // DYNAMIC LEVEL-ADAPTED QUICK PRACTICE!
      // Practice difficulty automatically scales with player's active level & rank
      final Map<MathSkillType, double> weights = {};
      user.skillPerformances.forEach((skill, perf) {
        double weight = 1.0 + ((100 - perf.accuracyPercentage) / 20);
        weights[skill] = weight;
      });

      _questions = MathQuestionEngine.generateQuestions(
        topic: _topic,
        difficulty: currentLevel.difficulty,
        count: count,
        tableNumber: _tableNumber,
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
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          currentQ.topic.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBlue,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        currentQ.expression,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : AppColors.darkNavy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Input Section (3D MCQ Options)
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
        childAspectRatio: 1.25,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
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
          borderRadius: 24,
          onTap: () => _submitAnswer(option),
          child: Center(
            child: Text(
              option,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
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
          child: Neumorphic3DCard(
            baseColor: AppColors.successGreen,
            borderRadius: 22,
            onTap: () => _submitAnswer('True'),
            child: const Center(
              child: Text(
                'TRUE',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: [
                    Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Neumorphic3DCard(
            baseColor: AppColors.errorRed,
            borderRadius: 22,
            onTap: () => _submitAnswer('False'),
            child: const Center(
              child: Text(
                'FALSE',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: [
                    Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
