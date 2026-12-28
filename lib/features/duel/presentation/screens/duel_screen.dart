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
          // BACKGROUND LAYER: DYNAMIC TUG-OF-WAR TERRITORY BAR WITH GLOW LINE
          Column(
            children: [
              // Player 1 Territory Background (Blue Arena)
              AnimatedExpanded(
                flex: _player1Flex,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF1E1B4B)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              // Golden Tug-of-War Beam Boundary Line
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFFBBF24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFBBF24).withOpacity(0.8),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              // Player 2 Territory Background (Red Arena)
              AnimatedExpanded(
                flex: _player2Flex,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF881337), Color(0xFF991B1B)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // FOREGROUND LAYER: FIXED STATIONARY PLAYER CONTROLS
          SafeArea(
            child: Column(
              children: [
                // TOP HALF: PLAYER 1 (Rotated 180°, Blue Arena)
                Expanded(
                  child: Transform.rotate(
                    angle: pi,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Header Controls
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
                                    onPressed: () => context.pop(),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
                                    onPressed: _showSettingsDialog,
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Center Equation Expression Card
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _currentQuestion.expression,
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 4),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // 3D Neumorphic 2x2 Option Buttons Grid (Blue Theme)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: _currentQuestion.options.length,
                            itemBuilder: (context, idx) {
                              final opt = _currentQuestion.options[idx];
                              return Neumorphic3DCard(
                                baseColor: AppColors.get3DColor(idx),
                                borderRadius: 18,
                                onTap: () => _handlePlayerTap(1, opt),
                                child: Center(
                                  child: Text(
                                    opt,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      shadows: [
                                        Shadow(color: Colors.black54, offset: Offset(0, 1.5), blurRadius: 3),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // BOTTOM HALF: PLAYER 2 (Right side up, Red Arena)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Header Controls
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
                                  onPressed: () => context.pop(),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
                                  onPressed: _showSettingsDialog,
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Center Equation Expression Card
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _currentQuestion.expression,
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 4),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // 3D Neumorphic 2x2 Option Buttons Grid (Red Theme)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _currentQuestion.options.length,
                          itemBuilder: (context, idx) {
                            final opt = _currentQuestion.options[idx];
                            return Neumorphic3DCard(
                              baseColor: AppColors.get3DColor(idx + 3),
                              borderRadius: 18,
                              onTap: () => _handlePlayerTap(2, opt),
                              child: Center(
                                child: Text(
                                  opt,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    shadows: [
                                      Shadow(color: Colors.black54, offset: Offset(0, 1.5), blurRadius: 3),
                                    ],
                                  ),
                                ),
                              ),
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
        ],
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
