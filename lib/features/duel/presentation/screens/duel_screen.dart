import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

class DuelScreen extends StatefulWidget {
  const DuelScreen({super.key});

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen> {
  int _player1Flex = 50;
  int _player2Flex = 50;

  String _selectedTopic = 'Addition';
  late MathQuestion _currentQuestion;
  bool _isGameOver = false;
  String _winnerName = '';

  // Deep, Clean 3D Answer Button Color Sets
  static const Map<String, Color> _pink = {
    'face': Color(0xFFE43B76),
    'highlight': Color(0xFFFF7AA8),
    'shadow': Color(0xFF750E30),
  };
  static const Map<String, Color> _cyan = {
    'face': Color(0xFF179BB0),
    'highlight': Color(0xFF5CE0F5),
    'shadow': Color(0xFF08414B),
  };
  static const Map<String, Color> _orange = {
    'face': Color(0xFFEB7A24),
    'highlight': Color(0xFFFFAE66),
    'shadow': Color(0xFF732E04),
  };
  static const Map<String, Color> _purple = {
    'face': Color(0xFF7A36C9),
    'highlight': Color(0xFFB57AF7),
    'shadow': Color(0xFF330D61),
  };
  static const Map<String, Color> _green = {
    'face': Color(0xFF159A6E),
    'highlight': Color(0xFF54DFB0),
    'shadow': Color(0xFF063D2B),
  };
  static const Map<String, Color> _yellow = {
    'face': Color(0xFFF2B718),
    'highlight': Color(0xFFFFE074),
    'shadow': Color(0xFF704E02),
  };
  static const Map<String, Color> _blue = {
    'face': Color(0xFF236AD6),
    'highlight': Color(0xFF6BA4FF),
    'shadow': Color(0xFF0A2554),
  };

  // Player 1 (Top Blue Arena): Pink, Cyan, Orange, Purple
  static const List<Map<String, Color>> _p1Palettes = [_pink, _cyan, _orange, _purple];

  // Player 2 (Bottom Red Arena): Pink, Yellow, Green, Cobalt Blue
  static const List<Map<String, Color>> _p2Palettes = [_pink, _yellow, _green, _blue];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _nextQuestion();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _nextQuestion() {
    final questions = MathQuestionEngine.generateQuestions(
      topic: _selectedTopic,
      difficulty: 'Medium',
      count: 1,
    );
    setState(() {
      _currentQuestion = questions.first;
    });
  }

  void _handlePlayerTap(int player, String answer) {
    if (_isGameOver) return;

    final isCorrect = answer.trim() == _currentQuestion.correctAnswer.trim();

    setState(() {
      if (player == 1) {
        if (isCorrect) {
          _player1Flex += 4;
        } else {
          _player1Flex -= 8;
        }
      } else {
        if (isCorrect) {
          _player1Flex -= 4;
        } else {
          _player1Flex += 8;
        }
      }

      if (_player1Flex > 100) _player1Flex = 100;
      if (_player1Flex < 0) _player1Flex = 0;
      _player2Flex = 100 - _player1Flex;

      if (_player1Flex >= 100) {
        _isGameOver = true;
        _winnerName = 'PLAYER 1 DOMINATES & WINS! 🏆';
      } else if (_player2Flex >= 100) {
        _isGameOver = true;
        _winnerName = 'PLAYER 2 DOMINATES & WINS! 🏆';
      }
    });

    if (!_isGameOver) {
      _nextQuestion();
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final dialogBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
        final textThemeColor = isDark ? Colors.white : const Color(0xFF1E293B);

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: Container(
                decoration: BoxDecoration(
                  color: dialogBg,
                  borderRadius: BorderRadius.circular(28.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 24.r,
                      offset: Offset(0, 10.h),
                    ),
                  ],
                  border: Border.all(
                    color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
                    width: 1.5.w,
                  ),
                ),
                padding: EdgeInsets.all(22.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Neumorphic3DCard(
                          gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
                          borderRadius: 16.r,
                          height: 46.r,
                          width: 46.r,
                          child: Icon(Icons.flash_on_rounded, color: Colors.white, size: 24.r),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'Duel Settings & Topic',
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w900,
                              color: textThemeColor,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, size: 22.r),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Divider(color: isDark ? Colors.white12 : Colors.black12),
                    SizedBox(height: 12.h),

                    Text(
                      'Select Duel Topic',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.sp, color: textThemeColor),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isDark ? Colors.white12 : Colors.black12,
                        ),
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        dropdownColor: dialogBg,
                        underline: const SizedBox.shrink(),
                        value: _selectedTopic,
                        items: ['Addition', 'Subtraction', 'Multiplication', 'Division', 'Mixed Maths']
                            .map((t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(
                                    t,
                                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.sp, color: textThemeColor),
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => _selectedTopic = val);
                        },
                      ),
                    ),
                    SizedBox(height: 22.h),

                    Neumorphic3DCard(
                      gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                      borderRadius: 18.r,
                      height: 50.h,
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _player1Flex = 50;
                          _player2Flex = 50;
                          _isGameOver = false;
                        });
                        _nextQuestion();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24.r),
                          SizedBox(width: 8.w),
                          Text(
                            'APPLY & RESTART MATCH',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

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
                    gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
                    borderRadius: 30.r,
                    height: 96.r,
                    width: 96.r,
                    child: Icon(Icons.emoji_events_rounded, size: 56.r, color: Colors.white),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    _winnerName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w900,
                      color: textThemeColor,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Neumorphic3DCard(
                    gradientColors: isDark
                        ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                        : const [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
                    borderRadius: 18.r,
                    padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.flash_on_rounded, size: 18.r, color: const Color(0xFFEF4444)),
                        SizedBox(width: 8.w),
                        Text(
                          'Territory Dominance: P1 ($_player1Flex%)  ⚔️  P2 ($_player2Flex%)',
                          style: AppTheme.numericTextStyle.copyWith(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : AppColors.darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32.h),

                  Neumorphic3DCard(
                    gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    borderRadius: 20.r,
                    height: 54.h,
                    onTap: () {
                      setState(() {
                        _player1Flex = 50;
                        _player2Flex = 50;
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
                          'PLAY REMATCH ➔',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            shadows: const [
                              Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Exit Duel Match',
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
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. DYNAMIC TUG-OF-WAR ARENA
          Column(
            children: [
              AnimatedExpanded(
                flex: _player1Flex,
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFF1F3A6D),
                ),
              ),

              const _BrassDividerBar(),

              AnimatedExpanded(
                flex: _player2Flex,
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFFA82429),
                ),
              ),
            ],
          ),

          // 2. PLAYER ARENA CONTROLS & DEEP 3D CLAY WIDGETS
          SafeArea(
            child: Column(
              children: [
                // TOP HALF: PLAYER 1 (Rotated 180°, Slate-Navy Arena)
                Expanded(
                  child: Transform.rotate(
                    angle: pi,
                    child: Padding(
                      padding: EdgeInsets.all(14.r),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _Clay3DQuestionPlate(
                            expression: _currentQuestion.expression,
                            plateBase: const Color(0xFF23427B),
                            topHighlight: const Color(0xFF355A9C),
                            bottomShadow: const Color(0xFF132547),
                          ),

                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.15,
                              crossAxisSpacing: 12.w,
                              mainAxisSpacing: 12.h,
                            ),
                            itemCount: _currentQuestion.options.length,
                            itemBuilder: (context, idx) {
                              final opt = _currentQuestion.options[idx];
                              final palette = _p1Palettes[idx % _p1Palettes.length];
                              return _Clay3DButton(
                                text: opt,
                                faceColor: palette['face']!,
                                highlightColor: palette['highlight']!,
                                shadowColor: palette['shadow']!,
                                onTap: () => _handlePlayerTap(1, opt),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                // BOTTOM HALF: PLAYER 2 (Right-side up, Crimson Red Arena)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(14.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Clay3DQuestionPlate(
                          expression: _currentQuestion.expression,
                          plateBase: const Color(0xFFB62C32),
                          topHighlight: const Color(0xFFD14348),
                          bottomShadow: const Color(0xFF6B1216),
                        ),

                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.15,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                          ),
                          itemCount: _currentQuestion.options.length,
                          itemBuilder: (context, idx) {
                            final opt = _currentQuestion.options[idx];
                            final palette = _p2Palettes[idx % _p2Palettes.length];
                            return _Clay3DButton(
                              text: opt,
                              faceColor: palette['face']!,
                              highlightColor: palette['highlight']!,
                              shadowColor: palette['shadow']!,
                              onTap: () => _handlePlayerTap(2, opt),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. CENTER FLOATING BRASS MATCH CONTROLS PILL
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.of(context).size.height / 2 - 22.h,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.6),
                      blurRadius: 14.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildBrassIconButton(
                      icon: Icons.close_rounded,
                      onTap: () => context.pop(),
                    ),
                    SizedBox(width: 8.w),
                    _buildBrassIconButton(
                      icon: Icons.tune_rounded,
                      onTap: _showSettingsDialog,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrassIconButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF7C2), Color(0xFFFBBF24), Color(0xFFD97706), Color(0xFF92400E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(color: Colors.white, width: 1.5.w),
        ),
        child: Icon(icon, color: Colors.white, size: 22.r),
      ),
    );
  }
}

class AnimatedExpanded extends StatelessWidget {
  final int flex;
  final Widget child;

  const AnimatedExpanded({
    super.key,
    required this.flex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: child,
    );
  }
}

class _BrassDividerBar extends StatelessWidget {
  const _BrassDividerBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6.h,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFF7C2), Color(0xFFFBBF24), Color(0xFFD97706), Color(0xFF92400E)],
        ),
      ),
    );
  }
}

class _Clay3DQuestionPlate extends StatelessWidget {
  final String expression;
  final Color plateBase;
  final Color topHighlight;
  final Color bottomShadow;

  const _Clay3DQuestionPlate({
    required this.expression,
    required this.plateBase,
    required this.topHighlight,
    required this.bottomShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: plateBase,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$expression = ?',
            style: AppTheme.numericTextStyle.copyWith(
              fontSize: 32.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _Clay3DButton extends StatelessWidget {
  final String text;
  final Color faceColor;
  final Color highlightColor;
  final Color shadowColor;
  final VoidCallback onTap;

  const _Clay3DButton({
    required this.text,
    required this.faceColor,
    required this.highlightColor,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: shadowColor,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Container(
          margin: EdgeInsets.all(2.5.r),
          decoration: BoxDecoration(
            color: highlightColor,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Container(
            margin: EdgeInsets.all(2.r),
            decoration: BoxDecoration(
              color: faceColor,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  style: AppTheme.numericTextStyle.copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
