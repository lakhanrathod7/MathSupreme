import 'dart:math';
import 'package:flutter/material.dart';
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
  int _player1Score = 0;
  int _player2Score = 0;
  int _targetPoints = 5;
  String _selectedTopic = 'Addition';

  late MathQuestion _currentQuestion;
  bool _isGameOver = false;
  String _winnerName = '';

  @override
  void initState() {
    super.initState();
    _nextQuestion();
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
        _player1Score += isCorrect ? 1 : -1;
        if (_player1Score < 0) _player1Score = 0;
      } else {
        _player2Score += isCorrect ? 1 : -1;
        if (_player2Score < 0) _player2Score = 0;
      }

      if (_player1Score >= _targetPoints) {
        _isGameOver = true;
        _winnerName = 'PLAYER 1 WINS! 🏆';
      } else if (_player2Score >= _targetPoints) {
        _isGameOver = true;
        _winnerName = 'PLAYER 2 WINS! 🏆';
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
              title: const Text('Duel Match Options', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  const SizedBox(height: 16),
                  const Text('Target Score', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [5, 10, 15].map((pts) {
                      final isSel = _targetPoints == pts;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: ChoiceChip(
                            selected: isSel,
                            label: Text('$pts Pts'),
                            selectedColor: AppColors.primaryBlue,
                            labelStyle: TextStyle(color: isSel ? Colors.white : null),
                            onSelected: (_) => setDialogState(() => _targetPoints = pts),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _player1Score = 0;
                      _player2Score = 0;
                      _isGameOver = false;
                    });
                    _nextQuestion();
                  },
                  child: const Text('Apply & Restart'),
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
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => context.pop(),
          ),
          title: const Text('Match Finished'),
        ),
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
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Final Score: P1 ($_player1Score) - P2 ($_player2Score)',
                  style: AppTheme.numericTextStyle.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _player1Score = 0;
                        _player2Score = 0;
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
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Math Duel ($_selectedTopic)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Match Options',
            onPressed: _showSettingsDialog,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // TOP HALF: PLAYER 1 (Rotated 180° for 2-player face-to-face play)
            Expanded(
              child: Transform.rotate(
                angle: pi,
                child: Container(
                  color: AppColors.primaryBlue.withOpacity(0.08),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('PLAYER 1', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue, fontSize: 16)),
                          Text('Score: $_player1Score / $_targetPoints', style: AppTheme.numericTextStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        _currentQuestion.expression,
                        style: AppTheme.numericTextStyle.copyWith(fontSize: 34, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: _currentQuestion.options.length,
                        itemBuilder: (context, idx) {
                          final opt = _currentQuestion.options[idx];
                          return ElevatedButton(
                            onPressed: () => _handlePlayerTap(1, opt),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(opt, style: AppTheme.numericTextStyle.copyWith(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Divider(height: 3, thickness: 3, color: AppColors.rewardGold),

            // BOTTOM HALF: PLAYER 2
            Expanded(
              child: Container(
                color: AppColors.warmIndigo.withOpacity(0.08),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('PLAYER 2', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.warmIndigo, fontSize: 16)),
                        Text('Score: $_player2Score / $_targetPoints', style: AppTheme.numericTextStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      _currentQuestion.expression,
                      style: AppTheme.numericTextStyle.copyWith(fontSize: 34, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: _currentQuestion.options.length,
                      itemBuilder: (context, idx) {
                        final opt = _currentQuestion.options[idx];
                        return ElevatedButton(
                          onPressed: () => _handlePlayerTap(2, opt),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.warmIndigo,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(opt, style: AppTheme.numericTextStyle.copyWith(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
    );
  }
}
