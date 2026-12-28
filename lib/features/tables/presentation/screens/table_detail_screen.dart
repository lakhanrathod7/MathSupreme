import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';

class TableDetailScreen extends ConsumerWidget {
  final int tableNumber;

  const TableDetailScreen({
    super.key,
    required this.tableNumber,
  });

  static const int _totalMultipliers = 20;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final isDark = user.isDarkMode;

    final foreground = isDark ? Colors.white : AppColors.darkNavy;
    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: foreground,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Table of $tableNumber',
          style: TextStyle(
            color: foreground,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Play Random Quiz for Table $tableNumber',
            icon: Icon(
              Icons.sports_esports_rounded,
              color: foreground,
              size: 24,
            ),
            onPressed: () => _openTableQuiz(context, 'practice'),
          ),
          const SizedBox(width: 6),
        ],
      ),

      body: MathBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 8),

              // 3D Neumorphic Start Random Quiz Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 20,
                  height: 54,
                  onTap: () => _openTableQuiz(context, 'practice'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'PRACTICE TABLE $tableNumber RANDOM QUIZ 🎮',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Table heading
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 19),
                child: Row(
                  children: [
                    Icon(
                      Icons.functions_rounded,
                      size: 21,
                      color: foreground,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      'Multiplication Grid',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '1–$_totalMultipliers',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.white60
                            : AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // One equation per row
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 2, 18, 20),
                  itemCount: _totalMultipliers,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final multiplier = index + 1;
                    final result = tableNumber * multiplier;

                    return _buildEquationCard(
                      multiplier: multiplier,
                      result: result,
                      color: AppColors.getTable3DColor(index),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // EQUATION CARD

  Widget _buildEquationCard({
    required int multiplier,
    required int result,
    required Color color,
  }) {
    return SizedBox(
      height: 64,
      child: Neumorphic3DCard(
        baseColor: color,
        borderRadius: 19,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            children: [
              // Step number
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$multiplier',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // Equation
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$tableNumber',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(
                            text: '  ×  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: '$multiplier',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(
                            text: '  =  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: '$result',
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        letterSpacing: 0.2,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            offset: Offset(0, 2),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                Icons.functions_rounded,
                size: 19,
                color: Colors.white.withOpacity(0.75),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // GAME NAVIGATION FOR SPECIFIC TABLE WITH RANDOM SHUFFLED QUESTIONS

  void _openTableQuiz(BuildContext context, String mode) {
    context.push(
      '/gameplay',
      extra: {
        'topic': 'Table of $tableNumber',
        'tableNumber': tableNumber,
        'mode': mode,
        'difficulty': 'Medium',
        'questionCount': 10,
      },
    );
  }
}
