import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/math_engine/math_question_engine.dart';
import '../../../../core/models/math_question.dart';
import '../../../../core/theme/app_theme.dart';

class DuelScreen extends StatefulWidget {
  const DuelScreen({super.key});

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen> {
  // Screen territory flex (out of 100 total)
  int _player1Flex = 50;
  int _player2Flex = 50;

  String _selectedTopic = 'Addition';
  late MathQuestion _currentQuestion;
  bool _isGameOver = false;
  String _winnerName = '';

  @override
  void initState() {
    super.initState();
    // Enable Fullscreen Immersive Sticky Mode (Hides status bar & navigation bar)
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _nextQuestion();
  }

  @override
  void dispose() {
    // Restore System UI Overlay when leaving duel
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
          _player1Flex += 4; // Winner gains +4% territory
        } else {
          // Double penalty (-8%) for wrong answer!
          _player1Flex -= 8;
        }
      } else {
        if (isCorrect) {
          _player1Flex -= 4; // P2 wins -> P1 loses 4%
        } else {
          // Double penalty: P2 wrong -> P1 gains 8%
          _player1Flex += 8;
        }
      }

      // Clamp limits (0 to 100)
      if (_player1Flex > 100) _player1Flex = 100;
      if (_player1Flex < 0) _player1Flex = 0;
      _player2Flex = 100 - _player1Flex;

      // Win Condition: 100% Territory Dominance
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
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Duel Territory Options', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Topic', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedTopic,
                    items: ['Addition', 'Subtraction', 'Multiplication', 'Division', 'Mixed Maths']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => _selectedTopic = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _player1Flex = 50;
                      _player2Flex = 50;
                      _isGameOver = false;
                    });
                    _nextQuestion();
                  },
                  child: const Text('Apply & Restart Match'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isGameOver) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events_rounded, size: 80, color: AppColors.rewardGold),
                const SizedBox(height: 16),
                Text(
                  _winnerName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Territory Dominance: P1 ($_player1Flex%) - P2 ($_player2Flex%)',
                  style: AppTheme.numericTextStyle.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _player1Flex = 50;
                        _player2Flex = 50;
                        _isGameOver = false;
                      });
                      _nextQuestion();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Play Rematch', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Exit Duel'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // BACKGROUND LAYER: DYNAMIC TUG-OF-WAR TERRITORY BAR
          Column(
            children: [
              // Player 1 Territory Background (Blue)
              AnimatedExpanded(
                flex: _player1Flex,
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFF1E3A8A), // Deep Vibrant Blue
                ),
              ),
              // Territory Boundary Line
              Container(
                height: 4,
                color: AppColors.rewardGold,
              ),
              // Player 2 Territory Background (Crimson)
              AnimatedExpanded(
                flex: _player2Flex,
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFF991B1B), // Deep Vibrant Crimson
                ),
              ),
            ],
          ),

          // FOREGROUND LAYER: FIXED STATIONARY PLAYER CONTROLS (NEVER SCROLL OR MOVE!)
          SafeArea(
            child: Column(
              children: [
                // TOP HALF: PLAYER 1 (Rotated 180°, Fixed Position)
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
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'P1: $_player1Flex%',
                                  style: AppTheme.numericTextStyle.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Fixed Equation Expression
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _currentQuestion.expression,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          // Fixed 2x2 Option Buttons Grid
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.3,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: _currentQuestion.options.length,
                            itemBuilder: (context, idx) {
                              final opt = _currentQuestion.options[idx];
                              return ElevatedButton(
                                onPressed: () => _handlePlayerTap(1, opt),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  foregroundColor: Colors.white,
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: Text(
                                  opt,
                                  style: AppTheme.numericTextStyle.copyWith(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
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

                // BOTTOM HALF: PLAYER 2 (Right side up, Fixed Position)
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
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'P2: $_player2Flex%',
                                style: AppTheme.numericTextStyle.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Fixed Equation Expression
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _currentQuestion.expression,
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Fixed 2x2 Option Buttons Grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: _currentQuestion.options.length,
                          itemBuilder: (context, idx) {
                            final opt = _currentQuestion.options[idx];
                            return ElevatedButton(
                              onPressed: () => _handlePlayerTap(2, opt),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.2),
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                opt,
                                style: AppTheme.numericTextStyle.copyWith(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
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
