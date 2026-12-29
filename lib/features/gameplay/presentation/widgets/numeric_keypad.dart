import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
        padding: EdgeInsets.all(4.r),
        child: Material(
          color: color ?? Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14.r),
          elevation: 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: onTap ?? () => onKeyPress(text),
            child: Container(
              height: 48.h,
              alignment: Alignment.center,
              child: Text(
                text,
                style: AppTheme.numericTextStyle.copyWith(
                  fontSize: 20.sp,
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
      mainAxisSize: MainAxisSize.min,
      children: [
        // Live Display Box
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkCardSurface
                : AppColors.lightBackground,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: currentInput.isEmpty
                  ? AppColors.lightBorder
                  : AppColors.primaryBlue,
              width: 2.w,
            ),
          ),
          child: Text(
            currentInput.isEmpty ? 'Tap digits...' : currentInput,
            textAlign: TextAlign.center,
            style: AppTheme.numericTextStyle.copyWith(
              fontSize: 24.sp,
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
