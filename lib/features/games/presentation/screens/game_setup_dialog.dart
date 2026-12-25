import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/math_games_data.dart';
import '../../../../core/theme/app_theme.dart';

class GameSetupDialog extends StatefulWidget {
  final MathGameItem game;

  const GameSetupDialog({
    super.key,
    required this.game,
  });

  @override
  State<GameSetupDialog> createState() => _GameSetupDialogState();
}

class _GameSetupDialogState extends State<GameSetupDialog> {
  String _difficulty = 'Medium';
  int _questionCount = 10;
  int _timeLimit = 60;
  bool _useKeypad = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: widget.game.color.withOpacity(0.12),
                  child: Icon(widget.game.icon, color: widget.game.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.game.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        widget.game.description,
                        style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Difficulty Segmented Control
            const Text('Difficulty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 6),
            Row(
              children: ['Easy', 'Medium', 'Hard'].map((diff) {
                final isSelected = _difficulty == diff;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: ChoiceChip(
                      selected: isSelected,
                      label: Text(diff, style: const TextStyle(fontSize: 12)),
                      onSelected: (_) => setState(() => _difficulty = diff),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Question Count
            const Text('Question Count', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 6),
            Row(
              children: [5, 10, 15, 20].map((count) {
                final isSelected = _questionCount == count;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: ChoiceChip(
                      selected: isSelected,
                      label: Text('$count', style: AppTheme.numericTextStyle.copyWith(fontSize: 12)),
                      onSelected: (_) => setState(() => _questionCount = count),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Time Limit
            const Text('Time Limit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 6),
            Row(
              children: [30, 60, 90].map((sec) {
                final isSelected = _timeLimit == sec;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: ChoiceChip(
                      selected: isSelected,
                      label: Text('${sec}s', style: AppTheme.numericTextStyle.copyWith(fontSize: 12)),
                      onSelected: (_) => setState(() => _timeLimit = sec),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Input Mode Toggle
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Use Custom Numeric Keypad', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              subtitle: const Text('Default is 4 Multiple-Choice options', style: TextStyle(fontSize: 11)),
              value: _useKeypad,
              onChanged: (val) => setState(() => _useKeypad = val),
            ),
            const SizedBox(height: 16),

            // Start Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/gameplay', extra: {
                    'mode': 'game',
                    'topic': widget.game.defaultTopic,
                    'difficulty': _difficulty,
                    'questionCount': _questionCount,
                    'timeLimit': _timeLimit,
                    'useKeypad': _useKeypad,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.game.color,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Start Game', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
