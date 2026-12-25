import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

class NumericKeypad extends StatelessWidget {
  final String currentInput;
  final ValueChanged<String> onKeyPress;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;

  const NumericKeypad({
    super.key,
    required this.currentInput,
    required this.onKeyPress,
    required this.onDelete,
    required this.onSubmit,
  });

  Widget _buildKey(BuildContext context, String text, {Color? color, VoidCallback? onTap}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Material(
          color: color ?? Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          elevation: 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap ?? () => onKeyPress(text),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              child: Text(
                text,
                style: AppTheme.numericTextStyle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color != null ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Live Display Box
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkCardSurface
                : AppColors.lightBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: currentInput.isEmpty
                  ? AppColors.lightBorder
                  : AppColors.primaryBlue,
              width: 2,
            ),
          ),
          child: Text(
            currentInput.isEmpty ? 'Tap digits...' : currentInput,
            textAlign: TextAlign.center,
            style: AppTheme.numericTextStyle.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: currentInput.isEmpty
                  ? AppColors.secondaryText.withOpacity(0.5)
                  : AppColors.primaryBlue,
            ),
          ),
        ),

        // Keypad Grid Rows
        Row(
          children: [
            _buildKey(context, '1'),
            _buildKey(context, '2'),
            _buildKey(context, '3'),
          ],
        ),
        Row(
          children: [
            _buildKey(context, '4'),
            _buildKey(context, '5'),
            _buildKey(context, '6'),
          ],
        ),
        Row(
          children: [
            _buildKey(context, '7'),
            _buildKey(context, '8'),
            _buildKey(context, '9'),
          ],
        ),
        Row(
          children: [
            _buildKey(context, '⌫', color: AppColors.errorRed.withOpacity(0.85), onTap: onDelete),
            _buildKey(context, '0'),
            _buildKey(context, '✓', color: AppColors.successGreen, onTap: onSubmit),
          ],
        ),
      ],
    );
  }
}
