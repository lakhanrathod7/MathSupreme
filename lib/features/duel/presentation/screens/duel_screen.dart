import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
              insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: dialogBg,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.all(22.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Neumorphic3DCard(
                          gradientColors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                          borderRadius: 16,
                          height: 46,
                          width: 46,
                          child: Icon(Icons.flash_on_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Duel Settings & Topic',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: textThemeColor,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 22),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(color: isDark ? Colors.white12 : Colors.black12),
                    const SizedBox(height: 12),

                    Text(
                      'Select Duel Topic',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: textThemeColor),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(14),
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
                                    style: TextStyle(fontWeight: FontWeight.w800, color: textThemeColor),
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => _selectedTopic = val);
                        },
                      ),
                    ),
                    const SizedBox(height: 22),

                    Neumorphic3DCard(
                      gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                      borderRadius: 18,
                      height: 50,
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
                        children: const [
                          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'APPLY & RESTART MATCH',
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
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Neumorphic3DCard(
                    gradientColors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                    borderRadius: 30,
                    height: 96,
                    width: 96,
                    child: Icon(Icons.emoji_events_rounded, size: 56, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _winnerName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: textThemeColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Neumorphic3DCard(
                    gradientColors: isDark
                        ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                        : const [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flash_on_rounded, size: 18, color: Color(0xFFEF4444)),
                        const SizedBox(width: 8),
                        Text(
                          'Territory Dominance: P1 ($_player1Flex%)  ⚔️  P2 ($_player2Flex%)',
                          style: AppTheme.numericTextStyle.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : AppColors.darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  Neumorphic3DCard(
                    gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    borderRadius: 20,
                    height: 54,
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
                      children: const [
                        Icon(Icons.refresh_rounded, color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'PLAY REMATCH ➔',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            shadows: [
                              Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Exit Duel Match',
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
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. DYNAMIC TUG-OF-WAR ARENA (Top: Slate-Navy #1F3A6D, Bottom: Crimson #A82429)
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

              // Simple Sleek Brass Metallic Divider Beam
              const _BrassDividerBar(),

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
                      padding: const EdgeInsets.all(16),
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
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.15,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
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

                const SizedBox(height: 12), // Clearance around central metallic brass beam

                // BOTTOM HALF: PLAYER 2 (Right-side up, Crimson Red Arena)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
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
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.15,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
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

          // 3. SINGLE FLOATING METALLIC BRASS CONTROLS IN TOP-RIGHT STATUS BAR ZONE
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFloatingBrassIcon(
                      icon: Icons.tune_rounded,
                      onTap: _showSettingsDialog,
                    ),
                    const SizedBox(width: 10),
                    _buildFloatingBrassIcon(
                      icon: Icons.close_rounded,
                      onTap: () => context.pop(),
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

  Widget _buildFloatingBrassIcon({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B).withOpacity(0.6),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: const Color(0xFFF5DF8A),
          size: 22,
          shadows: const [
            Shadow(
              color: Color(0xFF6E4E14),
              offset: Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SIMPLE SLEEK 3D METALLIC BRASS DIVIDER BAR
// -----------------------------------------------------------------------------
class _BrassDividerBar extends StatelessWidget {
  const _BrassDividerBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFC89B3C),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF5DF8A),
            Color(0xFFC89B3C),
            Color(0xFF6E4E14),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.55),
            blurRadius: 8,
            offset: const Offset(0, 3),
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
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: bottomShadow,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: topHighlight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: plateBase,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: bottomShadow.withOpacity(0.7),
              width: 2.5,
            ),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                expression,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF7F9FC),
                  letterSpacing: 0.5,
                  shadows: [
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
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!_isPressed)
              BoxShadow(
                color: Colors.black.withOpacity(0.55),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(3.5),
          decoration: BoxDecoration(
            color: widget.highlightColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.shadowColor.withOpacity(0.8),
              width: 1.5,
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
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 1.2,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 2,
                  right: 8,
                  child: Container(
                    width: 12,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    widget.text,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF7F9FC),
                      letterSpacing: 0.5,
                      shadows: [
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
