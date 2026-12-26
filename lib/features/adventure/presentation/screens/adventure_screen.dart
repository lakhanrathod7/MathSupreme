import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/adventure_data.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/level_detail_sheet.dart';
import '../widgets/winding_map_painter.dart';

class AdventureScreen extends ConsumerStatefulWidget {
  const AdventureScreen({super.key});

  @override
  ConsumerState<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends ConsumerState<AdventureScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _showLevelDetails(AdventureLevel level, bool isUnlocked) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LevelDetailSheet(
        level: level,
        isUnlocked: isUnlocked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final levels = AdventureData.levels;
    final completedCount = levels.where((l) => user.completedLevelIds.contains(l.id)).length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Adventure Map'),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.map_rounded, size: 16, color: AppColors.primaryBlue),
                const SizedBox(width: 6),
                Text(
                  '$completedCount/${levels.length}',
                  style: AppTheme.numericTextStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            reverse: true, // Start Level 1 at the bottom, winding upwards
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mapWidth = constraints.maxWidth;
                final nodeCount = levels.length;
                const rowHeight = 115.0;
                final totalMapHeight = nodeCount * rowHeight;

                final List<Offset> nodePositions = List.generate(nodeCount, (i) {
                  final y = totalMapHeight - (i * rowHeight) - (rowHeight / 2);
                  double xRatio = 0.5;
                  if (i % 4 == 0) xRatio = 0.5;
                  if (i % 4 == 1) xRatio = 0.76;
                  if (i % 4 == 2) xRatio = 0.5;
                  if (i % 4 == 3) xRatio = 0.24;

                  return Offset(mapWidth * xRatio, y);
                });

                return SizedBox(
                  width: mapWidth,
                  height: totalMapHeight,
                  child: Stack(
                    children: [
                      // Winding Path Custom Painter
                      CustomPaint(
                        size: Size(mapWidth, totalMapHeight),
                        painter: WindingMapPainter(
                          nodePositions: nodePositions,
                          pathColor: AppColors.primaryBlue,
                        ),
                      ),

                      // Level Nodes
                      ...List.generate(nodeCount, (index) {
                        final level = levels[index];
                        final pos = nodePositions[index];
                        final isFirst = index == 0;
                        final prevLevelCompleted = index == 0
                            ? true
                            : user.completedLevelIds.contains(levels[index - 1].id);
                        final isUnlocked = isFirst || prevLevelCompleted || level.isUnlocked;
                        final isCompleted = user.completedLevelIds.contains(level.id);

                        final updatedLevel = level.copyWith(
                          isUnlocked: isUnlocked,
                        );

                        return Positioned(
                          left: pos.dx - 36,
                          top: pos.dy - 36,
                          child: _EnhancedLevelNodeWidget(
                            level: updatedLevel,
                            isUnlocked: isUnlocked,
                            isCompleted: isCompleted,
                            pulseAnimation: _pulseController,
                            onTap: () => _showLevelDetails(updatedLevel, isUnlocked),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EnhancedLevelNodeWidget extends StatelessWidget {
  final AdventureLevel level;
  final bool isUnlocked;
  final bool isCompleted;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  const _EnhancedLevelNodeWidget({
    required this.level,
    required this.isUnlocked,
    required this.isCompleted,
    required this.pulseAnimation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrentPlayable = isUnlocked && !isCompleted;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, child) {
          final scale = isCurrentPlayable ? 1.0 + (pulseAnimation.value * 0.08) : 1.0;

          return Transform.scale(
            scale: scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Node Circle
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: !isUnlocked
                        ? LinearGradient(colors: [Colors.grey.shade400, Colors.grey.shade600])
                        : (isCompleted
                            ? const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)])
                            : LinearGradient(colors: [Colors.white, Colors.grey.shade100])),
                    border: Border.all(
                      color: !isUnlocked
                          ? Colors.grey.shade500
                          : (isCurrentPlayable ? AppColors.warmAmber : AppColors.primaryBlue),
                      width: isCurrentPlayable ? 4 : 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isCurrentPlayable ? AppColors.warmAmber : (isUnlocked ? AppColors.primaryBlue : Colors.black)).withOpacity(isCurrentPlayable ? 0.4 : 0.2),
                        blurRadius: isCurrentPlayable ? 12 : 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _buildNodeContent(),
                  ),
                ),
                const SizedBox(height: 4),

                // Pill Tag Label
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.primaryBlue
                        : (isUnlocked
                            ? (isDark ? AppColors.darkCardSurface : AppColors.darkNavy)
                            : Colors.grey.shade600),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    'Lvl ${level.levelNumber}',
                    style: AppTheme.numericTextStyle.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNodeContent() {
    if (!isUnlocked) {
      return const Icon(Icons.lock_rounded, color: Colors.white, size: 24);
    }

    if (level.type == LevelType.boss) {
      return Icon(
        Icons.workspace_premium_rounded,
        color: isCompleted ? Colors.white : AppColors.errorRed,
        size: 30,
      );
    }

    if (level.type == LevelType.reward) {
      return Icon(
        Icons.card_giftcard_rounded,
        color: isCompleted ? Colors.white : AppColors.rewardGold,
        size: 28,
      );
    }

    return Text(
      '${level.levelNumber}',
      style: AppTheme.numericTextStyle.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: isCompleted ? Colors.white : AppColors.primaryBlue,
      ),
    );
  }
}
