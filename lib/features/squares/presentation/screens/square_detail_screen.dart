import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class SquareDetailScreen extends StatelessWidget {
  final dynamic detailArgs;

  const SquareDetailScreen({
    super.key,
    required this.detailArgs,
  });

  @override
  Widget build(BuildContext context) {
    int number = 10;
    bool isRoot = false;

    if (detailArgs is Map<String, dynamic>) {
      number = detailArgs['number'] as int? ?? 10;
      isRoot = detailArgs['type'] == 'root';
    } else if (detailArgs is int) {
      number = detailArgs;
    }

    final square = number * number;
    final primaryColor = isRoot ? const Color(0xFF0284C7) : AppColors.accentPurple;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(isRoot ? 'Square Root of $square' : 'Square of $number'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Single Line Minimal Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: primaryColor.withOpacity(0.5), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      isRoot ? '√$square = $number' : '$number² = $square',
                      style: AppTheme.numericTextStyle.copyWith(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Practice Quiz Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.quiz_rounded, color: Colors.white),
                    label: Text(
                      isRoot ? 'Practice Square Roots Quiz' : 'Practice Squares Quiz',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      context.push('/gameplay', extra: {
                        'topic': isRoot ? 'Square Roots' : 'Squares',
                        'mode': 'practice',
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
