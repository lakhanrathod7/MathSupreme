import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/trick_question_engine.dart';
import '../../../../core/models/math_trick.dart';
import '../../../../core/models/trick_progress.dart';
import '../../../../core/providers/trick_progress_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/sky_scene_theme_toggle.dart';

class TrickPracticeScreen extends ConsumerStatefulWidget {
  final MathTrick trick;

  const TrickPracticeScreen({
    super.key,
    required this.trick,
  });

  @override
  ConsumerState<TrickPracticeScreen> createState() => _TrickPracticeScreenState();
}

class _TrickPracticeScreenState extends ConsumerState<TrickPracticeScreen> {
  late List<TrickPracticeQuestion> _questions;
  int _currentIndex = 0;
  int _correctAnswers = 0;
  String? _selectedAnswer;
  bool _isAnswerSubmitted = false;
  bool _isTimerMode = false;

  int _secondsRemaining = 20;
  Timer? _timer;
  final TextEditingController _typedController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  void _loadQuestions() {
    _questions = TrickQuestionEngine.generateSessionQuestions(widget.trick.id, count: 5);
    _currentIndex = 0;
    _correctAnswers = 0;
    _selectedAnswer = null;
    _isAnswerSubmitted = false;
    _typedController.clear();
    if (_isTimerMode) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 20;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        _submitAnswer(''); // Auto-submit timeout
      }
    });
  }

  void _submitAnswer(String answer) {
    if (_isAnswerSubmitted) return;
    _timer?.cancel();

    final currentQ = _questions[_currentIndex];
    final cleanUserAns = answer.trim();
    final cleanCorrectAns = currentQ.correctAnswer.trim();
    final isCorrect = cleanUserAns == cleanCorrectAns;

    setState(() {
      _selectedAnswer = cleanUserAns;
      _isAnswerSubmitted = true;
      if (isCorrect) _correctAnswers++;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _isAnswerSubmitted = false;
        _typedController.clear();
      });
      if (_isTimerMode) _startTimer();
    } else {
      _finishPractice();
    }
  }

  void _finishPractice() async {
    _timer?.cancel();
    final total = _questions.length;

    await ref.read(trickProgressProvider.notifier).recordPracticeResult(
          trickId: widget.trick.id,
          correctCount: _correctAnswers,
          totalCount: total,
        );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _typedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final notifier = ref.read(userProvider.notifier);
    final isDark = user.isDarkMode;
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    final progressMap = ref.watch(trickProgressProvider);
    final trickProgress = progressMap[widget.trick.id] ?? TrickProgress(trickId: widget.trick.id);

    // Summary Screen when completed all questions and answer submitted
    if (_currentIndex >= _questions.length - 1 && _isAnswerSubmitted) {
      return _buildSummaryScreen(context, trickProgress, isDark, textThemeColor);
    }

    final currentQ = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Practising: ${widget.trick.title}'),
        actions: [
          IconButton(
            tooltip: _isTimerMode ? 'Timer Active (20s)' : 'Enable 20s Timer',
            icon: Icon(
              _isTimerMode ? Icons.timer_rounded : Icons.timer_outlined,
              color: _isTimerMode ? const Color(0xFFF59E0B) : textThemeColor,
            ),
            onPressed: () {
              setState(() {
                _isTimerMode = !_isTimerMode;
                if (_isTimerMode && !_isAnswerSubmitted) {
                  _startTimer();
                } else {
                  _timer?.cancel();
                }
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Stage Progress Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: widget.trick.category.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: widget.trick.category.color),
                      ),
                      child: Text(
                        currentQ.stageTitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: widget.trick.category.color,
                        ),
                      ),
                    ),
                    Text(
                      'Question ${_currentIndex + 1} of ${_questions.length}',
                      style: AppTheme.numericTextStyle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white70 : AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Timer Bar (if active)
                if (_isTimerMode) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _secondsRemaining / 20.0,
                      backgroundColor: isDark ? Colors.white12 : Colors.black12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _secondsRemaining <= 5 ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 2. Question Card (3D Neumorphic)
                Expanded(
                  flex: 3,
                  child: Neumorphic3DCard(
                    gradientColors: isDark
                        ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                        : const [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
                    borderRadius: 24,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentQ.questionText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textThemeColor,
                          ),
                        ),
                        if (currentQ.mathExpression != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            currentQ.mathExpression!,
                            textAlign: TextAlign.center,
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Option Selection / Input Area
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: currentQ.options.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final option = currentQ.options[idx];
                            final isSelected = _selectedAnswer == option.trim();
                            final isCorrect = option.trim() == currentQ.correctAnswer.trim();

                            List<Color> btnColors = isDark
                                ? const [Color(0xFF334155), Color(0xFF1E293B)]
                                : const [Color(0xFFFFFFFF), Color(0xFFE2E8F0)];

                            if (_isAnswerSubmitted) {
                              if (isCorrect) {
                                btnColors = const [Color(0xFF10B981), Color(0xFF059669)];
                              } else if (isSelected) {
                                btnColors = const [Color(0xFFEF4444), Color(0xFFDC2626)];
                              }
                            }

                            return Neumorphic3DCard(
                              gradientColors: btnColors,
                              borderRadius: 16,
                              height: 52,
                              onTap: _isAnswerSubmitted ? null : () => _submitAnswer(option),
                              child: Text(
                                option,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  color: (_isAnswerSubmitted && (isCorrect || isSelected))
                                      ? Colors.white
                                      : textThemeColor,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Instant Solution / Feedback Card
                      if (_isAnswerSubmitted) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: (_selectedAnswer == currentQ.correctAnswer.trim())
                                ? const Color(0xFF10B981).withOpacity(0.15)
                                : const Color(0xFFEF4444).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: (_selectedAnswer == currentQ.correctAnswer.trim())
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    (_selectedAnswer == currentQ.correctAnswer.trim())
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: (_selectedAnswer == currentQ.correctAnswer.trim())
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFEF4444),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    (_selectedAnswer == currentQ.correctAnswer.trim())
                                        ? 'Correct Method! 🎉'
                                        : 'Solution & Breakdown',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.5,
                                      color: (_selectedAnswer == currentQ.correctAnswer.trim())
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFEF4444),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                currentQ.detailedSolution,
                                style: TextStyle(fontSize: 12, color: textThemeColor, height: 1.3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Action Button
                        Neumorphic3DCard(
                          gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                          borderRadius: 18,
                          height: 50,
                          onTap: _nextQuestion,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentIndex < _questions.length - 1 ? 'NEXT QUESTION ➔' : 'VIEW PRACTICE SUMMARY 🏆',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // PRACTICE RESULT SUMMARY SCREEN
  Widget _buildSummaryScreen(
    BuildContext context,
    TrickProgress progress,
    bool isDark,
    Color textThemeColor,
  ) {
    final acc = (_correctAnswers / _questions.length) * 100.0;
    final isMastered = acc >= 80.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice Summary'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                // 3D Header Badge
                Neumorphic3DCard(
                  gradientColors: isMastered
                      ? const [Color(0xFF10B981), Color(0xFF059669)]
                      : const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                  borderRadius: 26,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        isMastered ? Icons.workspace_premium_rounded : Icons.fitness_center_rounded,
                        size: 56,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isMastered ? 'METHOD MASTERED! 🎉' : 'KEEP PRACTISING! 💪',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Score: $_correctAnswers / ${_questions.length} Correct',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.stars_rounded, color: Color(0xFFF59E0B), size: 22),
                            const SizedBox(height: 4),
                            Text('${acc.round()}%', style: AppTheme.numericTextStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w900)),
                            const Text('Accuracy', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                        ),
                        child: Column(
                          children: [
                            Icon(progress.status.icon, color: progress.status.color, size: 22),
                            const SizedBox(height: 4),
                            Text(progress.status.displayName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: progress.status.color)),
                            const Text('Status', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 3D Retry / Generate Similar Questions Button
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                  borderRadius: 20,
                  height: 52,
                  onTap: _loadQuestions,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'PRACTISE AGAIN (NEW QUESTIONS) 🔄',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                TextButton(
                  onPressed: () => context.pop(),
                  child: Text(
                    'Back to Trick Details',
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
}
