
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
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
    final notifier = ref.read(userProvider.notifier);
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
      ),

      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 5),

            // Compact game options
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildModeCard(
                      title: 'Practice Quiz',
                      subtitle: 'Learn at your pace',
                      icon: Icons.school_rounded,
                      color: const Color(0xFF7041D9),
                      isDark: isDark,
                      onTap: () => _openGame(context, 'practice'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildModeCard(
                      title: 'Speed Challenge',
                      subtitle: '60 second challenge',
                      icon: Icons.bolt_rounded,
                      color: const Color(0xFFF07819),
                      isDark: isDark,
                      onTap: () => _openGame(context, 'timed'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 19),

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
                    'Multiplication Table',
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
    );
  }

  // COMPACT GAME OPTIONS

  Widget _buildModeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCardSurface
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? AppColors.darkBorder
                  : const Color(0xFFECEAF0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  isDark ? 0.12 : 0.045,
                ),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? Colors.white
                            : AppColors.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? Colors.white60
                            : AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: color,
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

  // GAME NAVIGATION

  void _openGame(BuildContext context, String mode) {
    context.push(
      '/gameplay',
      extra: {
        'topic': 'Multiplication Tables (1–20)',
        'tableNumber': tableNumber,
        'mode': mode,
      },
    );
  }
}
