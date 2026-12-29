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
                      fontSize: 24.sp,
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
                            fontSize: 13.sp,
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
                            shadows: [
                              Shadow(color: Colors.black45, offset: Offset(0, 1.5.h), blurRadius: 3.r),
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
      backgroundColor: const Color(0xFF1F3A6D),
      body: Stack(
        children: [
          // 1. DYNAMIC TUG-OF-WAR ARENA (Top: Slate-Navy #1F3A6D, Bottom: Crimson #A82429 - 50/50 Initial Split)
          Column(
            children: [
              // Player 1 Arena (Slate-Navy Blue #1F3A6D)
              AnimatedExpanded(
                flex: _player1Flex,
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFF1F3A6D),
                ),
              ),

              // Thin Metallic Brass Divider Line (Spans 100% width)
              const _ThinBrassDividerLine(),

              // Player 2 Arena (Crimson Red #A82429)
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
                      padding: EdgeInsets.all(16.r),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // 1. Question Plate (Middle of view)
                          _Clay3DQuestionPlate(
                            expression: _currentQuestion.expression,
                            plateBase: const Color(0xFF23427B),
                            topHighlight: const Color(0xFF355A9C),
                            bottomShadow: const Color(0xFF132547),
                          ),

                          // 2. Deep 3D Option Buttons Grid
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.15,
                              crossAxisSpacing: 14.w,
                              mainAxisSpacing: 14.h,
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

                SizedBox(height: 12.h),

                // BOTTOM HALF: PLAYER 2 (Right-side up, Crimson Red Arena)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(16.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // 1. Middle: Deep 3D Question Plate
                        _Clay3DQuestionPlate(
                          expression: _currentQuestion.expression,
                          plateBase: const Color(0xFFB62C32),
                          topHighlight: const Color(0xFFD14348),
                          bottomShadow: const Color(0xFF6B1216),
                        ),

                        // 2. Bottom Row: Deep 3D Option Buttons Grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.15,
                            crossAxisSpacing: 14.w,
                            mainAxisSpacing: 14.h,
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

          // 3. GLOSSY 3D BUTTONS FIXED AT THE EXACT CENTER OF THE SCREEN & DIVIDER LINE (NO BLACK BOX)
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.of(context).size.height / 2 - 20.r,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Settings Button (Blue-Teal 3D Gradient)
                  _buildGlossy3DButton(
                    icon: Icons.tune_rounded,
                    topHighlight: const Color(0xFF4DA8DA),
                    topGradientColor: const Color(0xFF1D7FA8),
                    bottomGradientColor: const Color(0xFF0E5A8A),
                    bottomBevelColor: const Color(0xFF093D60),
                    innerBorderColor: const Color(0xFF7AC5E8),
                    shadowColor: const Color(0xFF072F4A),
                    onTap: _showSettingsDialog,
                  ),
                  SizedBox(width: 12.w),

                  // Close 'X' Button (Crimson-Red 3D Gradient)
                  _buildGlossy3DButton(
                    icon: Icons.close_rounded,
                    topHighlight: const Color(0xFFF26B74),
                    topGradientColor: const Color(0xFFD93848),
                    bottomGradientColor: const Color(0xFFB01E2E),
                    bottomBevelColor: const Color(0xFF7A121D),
                    innerBorderColor: const Color(0xFFF799A0),
                    shadowColor: const Color(0xFF5C0D16),
                    onTap: () => context.pop(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlossy3DButton({
    required IconData icon,
    required Color topHighlight,
    required Color topGradientColor,
    required Color bottomGradientColor,
    required Color bottomBevelColor,
    required Color innerBorderColor,
    required Color shadowColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bottomBevelColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.40),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Container(
          margin: EdgeInsets.only(bottom: 3.h),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: innerBorderColor.withOpacity(0.40),
              width: 1.2.w,
            ),
            gradient: LinearGradient(
              colors: [topGradientColor, bottomGradientColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              // Curved Semi-transparent White Reflection Gloss (Top 35%)
              Positioned(
                top: 1.h,
                left: 4.w,
                right: 4.w,
                height: 12.h,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        topHighlight.withOpacity(0.60),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),

              // White Icon with Subtle Dark Drop Shadow
              Center(
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 20.r,
                  shadows: [
                    Shadow(
                      color: shadowColor,
                      offset: const Offset(0, 1.5),
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// THIN 3D METALLIC BRASS DIVIDER LINE
// -----------------------------------------------------------------------------
class _ThinBrassDividerLine extends StatelessWidget {
  const _ThinBrassDividerLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 8.h, // Elegant, thin 100% connected gold divider line
      decoration: BoxDecoration(
        color: const Color(0xFFC89B3C),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFF7C2),
            Color(0xFFFBBF24),
            Color(0xFFC89B3C),
            Color(0xFF92400E),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.50),
            blurRadius: 6.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3D CHAMFERED BEVELED QUESTION PLATE WIDGET
// -----------------------------------------------------------------------------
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
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: bottomShadow,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 14.r,
            offset: Offset(0, 7.h),
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(4.r),
        decoration: BoxDecoration(
          color: topHighlight,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: plateBase,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: bottomShadow.withOpacity(0.7),
              width: 2.5.w,
            ),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                expression,
                style: TextStyle(
                  fontSize: 34.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFF7F9FC),
                  letterSpacing: 0.5,
                  shadows: const [
                    Shadow(
                      color: Color(0x80000000),
                      offset: Offset(0, 2.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3D DEEP GLOSSY CLAYMOPRHIC BUTTON WIDGET WITH CORNER GLINT
// -----------------------------------------------------------------------------
class _Clay3DButton extends StatefulWidget {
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
  State<_Clay3DButton> createState() => _Clay3DButtonState();
}

class _Clay3DButtonState extends State<_Clay3DButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, _isPressed ? 5 : 0, 0),
        decoration: BoxDecoration(
          color: widget.shadowColor,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!_isPressed)
              BoxShadow(
                color: Colors.black.withOpacity(0.55),
                blurRadius: 10.r,
                offset: Offset(0, 6.h),
              ),
          ],
        ),
        child: Container(
          padding: EdgeInsets.all(3.5.r),
          decoration: BoxDecoration(
            color: widget.highlightColor,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: widget.shadowColor.withOpacity(0.8),
              width: 1.5.w,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.lerp(widget.faceColor, Colors.white, 0.25)!,
                  widget.faceColor,
                  Color.lerp(widget.faceColor, Colors.black, 0.2)!,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.5, 1.0],
              ),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 1.2.w,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 2.h,
                  right: 8.w,
                  child: Container(
                    width: 12.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFF7F9FC),
                      letterSpacing: 0.5,
                      shadows: const [
                        Shadow(
                          color: Color(0x73000000),
                          offset: Offset(0, 2),
                          blurRadius: 3,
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
    return AnimatedFlexible(
      flex: flex,
      child: child,
    );
  }
}

class AnimatedFlexible extends ImplicitlyAnimatedWidget {
  final int flex;
  final Widget child;

  const AnimatedFlexible({
    super.key,
    required this.flex,
    required this.child,
    super.duration = const Duration(milliseconds: 350),
    super.curve = Curves.easeInOutCubic,
  });

  @override
  ImplicitlyAnimatedWidgetState<AnimatedFlexible> createState() => _AnimatedFlexibleState();
}

class _AnimatedFlexibleState extends AnimatedWidgetBaseState<AnimatedFlexible> {
  IntTween? _flexTween;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _flexTween = visitor(
      _flexTween,
      widget.flex,
      (dynamic value) => IntTween(begin: value as int),
    ) as IntTween?;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: _flexTween?.evaluate(animation) ?? widget.flex,
      child: widget.child,
    );
  }
}
