import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/adventure_data.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/models/rank_system.dart';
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
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Auto-scroll to current playable level on screen open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentLevel();
    });
  }

  void _scrollToCurrentLevel() {
    final user = ref.read(userProvider);
    final completedCount = user.completedLevelIds.length;

    const rowHeight = 115.0;
    final targetOffset = completedCount * rowHeight;

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scrollController.dispose();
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
    final completedCount = user.completedLevelIds.length;
    final currentLevelNum = completedCount + 1;
    final currentRank = RankSystem.getRankForLevel(currentLevelNum);

    final maxRenderLevel = max(1100, completedCount + 150);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            Icon(currentRank.icon, color: currentRank.primaryColor, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                currentRank.fullRankTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: currentRank.primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFBBF24)),
                const SizedBox(width: 4),
                Text(
                  '${user.totalStarsEarned}',
                  style: AppTheme.numericTextStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: currentRank.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Rank Info Header Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: currentRank.primaryColor.withOpacity(0.12),
                  border: Border(bottom: BorderSide(color: currentRank.primaryColor.withOpacity(0.3), width: 1)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: currentRank.primaryColor,
                      child: Icon(currentRank.icon, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentRank.fullRankTitle.toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              color: currentRank.primaryColor,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Level $currentLevelNum • ${(currentRank.endLevel - currentLevelNum + 1)} levels until promotion',
                            style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Single Continuous Winding Level Map Path
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final mapWidth = constraints.maxWidth;
                    const rowHeight = 115.0;
                    final totalMapHeight = maxRenderLevel * rowHeight;

                    final List<Offset> nodePositions = List.generate(maxRenderLevel, (i) {
                      final y = i * rowHeight + (rowHeight / 2);
                      double xRatio = 0.5;
                      if (i % 4 == 0) xRatio = 0.5;
                      if (i % 4 == 1) xRatio = 0.76;
                      if (i % 4 == 2) xRatio = 0.5;
                      if (i % 4 == 3) xRatio = 0.24;

                      return Offset(mapWidth * xRatio, y);
                    });

                    return SingleChildScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: SizedBox(
                        width: mapWidth,
                        height: totalMapHeight,
                        child: Stack(
                          children: [
                            // Continuous Winding Path Custom Painter
                            CustomPaint(
                              size: Size(mapWidth, totalMapHeight),
                              painter: WindingMapPainter(
                                nodePositions: nodePositions,
                                pathColor: currentRank.primaryColor,
                              ),
                            ),

                            // Level Nodes & Rank Milestone Banners
                            ...List.generate(maxRenderLevel, (index) {
                              final levelNum = index + 1;
                              final level = AdventureData.getLevel(levelNum);
                              final pos = nodePositions[index];

                              final isFirst = index == 0;
                              final prevCompleted = isFirst
                                  ? true
                                  : user.completedLevelIds.contains('adv_lvl_$index');

                              final isUnlocked = isFirst || prevCompleted;
                              final isCompleted = user.completedLevelIds.contains(level.id);
                              final earnedStars = user.levelStars(level.id);
                              final levelRank = RankSystem.getRankForLevel(levelNum);

                              final updatedLevel = level.copyWith(
                                isUnlocked: isUnlocked,
                                stars: earnedStars,
                              );

                              final isMilestone = RankSystem.rankMilestoneLevels.contains(levelNum);

                              return Stack(
                                children: [
                                  // Rank Milestone Banner
                                  if (isMilestone)
                                    Positioned(
                                      left: 20,
                                      top: pos.dy - 65,
                                      right: 20,
                                      child: _buildRankMilestoneBanner(context, levelRank, levelNum),
                                    ),

                                  // Level Node
                                  Positioned(
                                    left: pos.dx - 36,
                                    top: pos.dy - 36,
                                    child: _EnhancedLevelNodeWidget(
                                      level: updatedLevel,
                                      isUnlocked: isUnlocked,
                                      isCompleted: isCompleted,
                                      rankColor: levelRank.primaryColor,
                                      pulseAnimation: _pulseController,
                                      onTap: () => _showLevelDetails(updatedLevel, isUnlocked),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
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

  Widget _buildRankMilestoneBanner(BuildContext context, RankInfo rank, int levelNum) {
    final nextRank = RankSystem.getRankForLevel(levelNum + 1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [rank.primaryColor, nextRank.primaryColor],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: rank.primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(nextRank.icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'PROMOTION BOUNDARY • ${nextRank.fullRankTitle.toUpperCase()} AHEAD',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnhancedLevelNodeWidget extends StatelessWidget {
  final AdventureLevel level;
  final bool isUnlocked;
  final bool isCompleted;
  final Color rankColor;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  const _EnhancedLevelNodeWidget({
    required this.level,
    required this.isUnlocked,
    required this.isCompleted,
    required this.rankColor,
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
                            ? LinearGradient(colors: [rankColor, rankColor.withOpacity(0.8)])
                            : LinearGradient(colors: [Colors.white, Colors.grey.shade100])),
                    border: Border.all(
                      color: !isUnlocked
                          ? Colors.grey.shade500
                          : (isCurrentPlayable ? AppColors.warmAmber : rankColor),
                      width: isCurrentPlayable ? 4 : 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isCurrentPlayable ? AppColors.warmAmber : (isUnlocked ? rankColor : Colors.black)).withOpacity(isCurrentPlayable ? 0.4 : 0.2),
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

                // Stars Display for Completed Levels
                if (isCompleted && level.stars > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (idx) {
                      return Icon(
                        idx < level.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 11,
                        color: idx < level.stars ? const Color(0xFFFBBF24) : Colors.grey.shade400,
                      );
                    }),
                  )
                else
                  // Pill Tag Label
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? rankColor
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
        color: isCompleted ? Colors.white : rankColor,
      ),
    );
  }
}
