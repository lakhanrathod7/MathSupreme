import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/trick_question_engine.dart';
import '../../../../core/models/math_trick.dart';
import '../../../../core/models/trick_progress.dart';
import '../../../../core/providers/trick_progress_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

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

  // Vibrant 3D Option Color Palettes
  static const List<List<Color>> _optionGradients = [
    [Color(0xFF8B5CF6), Color(0xFF6D28D9)], // Purple
    [Color(0xFF0284C7), Color(0xFF0369A1)], // Ocean Blue
    [Color(0xFFF97316), Color(0xFFC2410C)], // Vibrant Orange
    [Color(0xFF10B981), Color(0xFF047857)], // Emerald Green
  ];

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
    final isDark = user.isDarkMode;
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    final progressMap = ref.watch(trickProgressProvider);
    final trickProgress = progressMap[widget.trick.id] ?? TrickProgress(trickId: widget.trick.id);

    // Summary Screen when completed all questions and answer submitted
    if (_currentIndex >= _questions.length - 1 && _isAnswerSubmitted) {
      return _buildSummaryScreen(context, trickProgress, isDark, textThemeColor);
    }

    final currentQ = _questions[_currentIndex];
    final categoryColor = widget.trick.category.color;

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
          SizedBox(width: 8.w),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Stage Progress Header with Vibrant Category Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [categoryColor, Color.lerp(categoryColor, Colors.black, 0.25)!],
                        ),
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: categoryColor.withOpacity(0.35),
                            blurRadius: 8.r,
                            offset: Offset(0, 3.h),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(widget.trick.category.icon, size: 14.r, color: Colors.white),
                          SizedBox(width: 6.w),
                          Text(
                            currentQ.stageTitle,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Question ${_currentIndex + 1} of ${_questions.length}',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white70 : AppColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // Timer Bar (if active)
                if (_isTimerMode) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: LinearProgressIndicator(
                      value: _secondsRemaining / 20.0,
                      minHeight: 8.h,
                      backgroundColor: isDark ? Colors.white12 : Colors.black12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _secondsRemaining <= 5 ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                ],

                // 2. Question Card (Vibrant 3D Neumorphic)
                Expanded(
                  flex: 3,
                  child: Neumorphic3DCard(
                    gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8), Color(0xFF1E40AF)],
                    borderRadius: 24.r,
                    padding: EdgeInsets.all(18.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentQ.questionText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            shadows: const [
                              Shadow(color: Colors.black38, offset: Offset(0, 1.5), blurRadius: 3),
                            ],
                          ),
                        ),
                        if (currentQ.mathExpression != null) ...[
                          SizedBox(height: 10.h),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              currentQ.mathExpression!,
                              textAlign: TextAlign.center,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFFBBF24),
                                shadows: const [
                                  Shadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 4),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                // 3. Option Selection Area
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: currentQ.options.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (context, idx) {
                            final option = currentQ.options[idx];
                            final isSelected = _selectedAnswer == option.trim();
                            final isCorrect = option.trim() == currentQ.correctAnswer.trim();

                            List<Color> btnColors = _optionGradients[idx % _optionGradients.length];

                            if (_isAnswerSubmitted) {
                              if (isCorrect) {
                                btnColors = const [Color(0xFF10B981), Color(0xFF059669)];
                              } else if (isSelected) {
                                btnColors = const [Color(0xFFEF4444), Color(0xFFDC2626)];
                              } else {
                                btnColors = isDark
                                    ? const [Color(0xFF334155), Color(0xFF1E293B)]
                                    : const [Color(0xFFCBD5E1), Color(0xFF94A3B8)];
                              }
                            }

                            return Neumorphic3DCard(
                              gradientColors: btnColors,
                              borderRadius: 16.r,
                              height: 50.h,
                              onTap: _isAnswerSubmitted ? null : () => _submitAnswer(option),
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    option,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15.sp,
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

                      // Instant Solution / Feedback Card
                      if (_isAnswerSubmitted) ...[
                        SizedBox(height: 10.h),
                        Container(
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: (_selectedAnswer == currentQ.correctAnswer.trim())
                                ? const Color(0xFF10B981).withOpacity(0.15)
                                : const Color(0xFFEF4444).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: (_selectedAnswer == currentQ.correctAnswer.trim())
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                              width: 1.5.w,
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
                                    size: 20.r,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    (_selectedAnswer == currentQ.correctAnswer.trim())
                                        ? 'Correct Method! 🎉'
                                        : 'Solution & Breakdown',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.sp,
                                      color: (_selectedAnswer == currentQ.correctAnswer.trim())
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFEF4444),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                currentQ.detailedSolution,
                                style: TextStyle(fontSize: 11.5.sp, color: textThemeColor, height: 1.3),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10.h),

                        // Action Button
                        Neumorphic3DCard(
                          gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                          borderRadius: 18.r,
                          height: 48.h,
                          onTap: _nextQuestion,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentIndex < _questions.length - 1 ? 'NEXT QUESTION ➔' : 'VIEW PRACTICE SUMMARY 🏆',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  shadows: const [
                                    Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                                  ],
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
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(20.r),
            child: Column(
              children: [
                // 3D Header Badge
                Neumorphic3DCard(
                  gradientColors: isMastered
                      ? const [Color(0xFF10B981), Color(0xFF059669)]
                      : const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                  borderRadius: 26.r,
                  padding: EdgeInsets.all(22.r),
                  child: Column(
                    children: [
                      Icon(
                        isMastered ? Icons.workspace_premium_rounded : Icons.fitness_center_rounded,
                        size: 52.r,
                        color: Colors.white,
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        isMastered ? 'METHOD MASTERED! 🎉' : 'KEEP PRACTISING! 💪',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Score: $_correctAnswers / ${_questions.length} Correct',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.stars_rounded, color: const Color(0xFFF59E0B), size: 22.r),
                            SizedBox(height: 4.h),
                            Text('${acc.round()}%', style: AppTheme.numericTextStyle.copyWith(fontSize: 17.sp, fontWeight: FontWeight.w900)),
                            Text('Accuracy', style: TextStyle(fontSize: 10.5.sp, color: AppColors.secondaryText)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                        ),
                        child: Column(
                          children: [
                            Icon(progress.status.icon, color: progress.status.color, size: 22.r),
                            SizedBox(height: 4.h),
                            Text(progress.status.displayName, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w900, color: progress.status.color)),
                            Text('Status', style: TextStyle(fontSize: 10.5.sp, color: AppColors.secondaryText)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 22.h),

                // 3D Retry / Generate Similar Questions Button
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 20.r,
                  height: 50.h,
                  onTap: _loadQuestions,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.refresh_rounded, color: Colors.white, size: 22.r),
                      SizedBox(width: 8.w),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'PRACTISE AGAIN (NEW QUESTIONS) 🔄',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),

                TextButton(
                  onPressed: () => context.pop(),
                  child: Text(
                    'Back to Trick Details',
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
}
