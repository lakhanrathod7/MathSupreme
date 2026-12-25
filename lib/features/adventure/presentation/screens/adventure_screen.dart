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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Adventure Map'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Adventure Header Banner
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF172554)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.explore_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Mixed Arithmetic Journey',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '50 levels progressing from Easy to Expert!',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Winding Map Vertical Scroll
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final mapWidth = constraints.maxWidth;
                      final nodeCount = AdventureData.levels.length;
                      const rowHeight = 110.0;
                      final totalMapHeight = nodeCount * rowHeight;

                      final List<Offset> nodePositions = List.generate(nodeCount, (i) {
                        final y = totalMapHeight - (i * rowHeight) - (rowHeight / 2);
                        double xRatio = 0.5;
                        if (i % 4 == 0) xRatio = 0.5;
                        if (i % 4 == 1) xRatio = 0.75;
                        if (i % 4 == 2) xRatio = 0.5;
                        if (i % 4 == 3) xRatio = 0.25;

                        return Offset(mapWidth * xRatio, y);
                      });

                      return SizedBox(
                        width: mapWidth,
                        height: totalMapHeight,
                        child: Stack(
                          children: [
                            CustomPaint(
                              size: Size(mapWidth, totalMapHeight),
                              painter: WindingMapPainter(
                                nodePositions: nodePositions,
                                pathColor: AppColors.primaryBlue,
                              ),
                            ),

                            ...List.generate(nodeCount, (index) {
                              final level = AdventureData.levels[index];
                              final pos = nodePositions[index];
                              final isFirst = index == 0;
                              final prevLevelCompleted = index == 0
                                  ? true
                                  : user.completedLevelIds.contains(AdventureData.levels[index - 1].id);
                              final isUnlocked = isFirst || prevLevelCompleted || level.isUnlocked;
                              final isCompleted = user.completedLevelIds.contains(level.id);

                              final updatedLevel = level.copyWith(
                                isUnlocked: isUnlocked,
                              );

                              return Positioned(
                                left: pos.dx - 36,
                                top: pos.dy - 36,
                                child: _LevelNodeWidget(
                                  level: updatedLevel,
                                  isUnlocked: isUnlocked,
                                  isCompleted: isCompleted,
                                  worldColor: AppColors.primaryBlue,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelNodeWidget extends StatelessWidget {
  final AdventureLevel level;
  final bool isUnlocked;
  final bool isCompleted;
  final Color worldColor;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  const _LevelNodeWidget({
    required this.level,
    required this.isUnlocked,
    required this.isCompleted,
    required this.worldColor,
    required this.pulseAnimation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrentPlayable = isUnlocked && !isCompleted;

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
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: !isUnlocked
                        ? Colors.grey.shade400
                        : (isCompleted ? worldColor : Colors.white),
                    border: Border.all(
                      color: !isUnlocked
                          ? Colors.grey.shade500
                          : worldColor,
                      width: isCurrentPlayable ? 4 : 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isUnlocked ? worldColor : Colors.black).withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _buildNodeContent(),
                  ),
                ),
                const SizedBox(height: 2),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: isUnlocked ? AppColors.darkNavy : Colors.grey.shade600,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Lvl ${level.levelNumber}',
                    style: AppTheme.numericTextStyle.copyWith(
                      fontSize: 10,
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
        size: 28,
      );
    }

    if (level.type == LevelType.reward) {
      return Icon(
        Icons.card_giftcard_rounded,
        color: isCompleted ? Colors.white : AppColors.rewardGold,
        size: 26,
      );
    }

    return Text(
      '${level.levelNumber}',
      style: AppTheme.numericTextStyle.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: isCompleted ? Colors.white : worldColor,
      ),
    );
  }
}
