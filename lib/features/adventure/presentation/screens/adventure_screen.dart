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

class AdventureScreen extends ConsumerStatefulWidget {
  const AdventureScreen({super.key});

  @override
  ConsumerState<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends ConsumerState<AdventureScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late ScrollController _scrollController;

  static const double _rowHeight = 118.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentLevel();
    });
  }

  void _scrollToCurrentLevel() {
    final user = ref.read(userProvider);
    final completedCount = user.completedLevelIds.length;

    final targetOffset = completedCount * _rowHeight;

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 700),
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

    final totalLevelsCount = max(1100, completedCount + 150);
    final rankLevelsCompleted = max(0, currentLevelNum - currentRank.startLevel);
    final rankProgressRatio = (rankLevelsCompleted / currentRank.totalLevelsInRank).clamp(0.0, 1.0);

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
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFDE68A), width: 1),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFBBF24)),
                const SizedBox(width: 4),
                Text(
                  '${user.totalStarsEarned}',
                  style: AppTheme.numericTextStyle.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: const Color(0xFFD97706),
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
              // Premium 3D Floating Rank Card Banner
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [currentRank.primaryColor, currentRank.badgeColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.35), width: 1.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: currentRank.primaryColor.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Icon(currentRank.icon, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentRank.fullRankTitle.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Level $currentLevelNum • ${(currentRank.endLevel - currentLevelNum + 1)} levels until rank promotion',
                                style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Rank Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: rankProgressRatio,
                        minHeight: 7,
                        backgroundColor: Colors.white.withOpacity(0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // SILKY SMOOTH VIRTUALIZED LISTVIEW (Lazy renders visible nodes at 60 FPS!)
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final mapWidth = constraints.maxWidth;

                    return ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      itemCount: totalLevelsCount,
                      itemExtent: _rowHeight,
                      itemBuilder: (context, index) {
                        final levelNum = index + 1;
                        final level = AdventureData.getLevel(levelNum);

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

                        // Node X Position
                        double xRatio = 0.50;
                        if (index % 4 == 0) xRatio = 0.50;
                        if (index % 4 == 1) xRatio = 0.76;
                        if (index % 4 == 2) xRatio = 0.50;
                        if (index % 4 == 3) xRatio = 0.24;

                        final currentX = mapWidth * xRatio;
                        final currentY = _rowHeight / 2;

                        // Prev Node X Position for path segment
                        double prevXRatio = 0.50;
                        if (index > 0) {
                          final prevIndex = index - 1;
                          if (prevIndex % 4 == 0) prevXRatio = 0.50;
                          if (prevIndex % 4 == 1) prevXRatio = 0.76;
                          if (prevIndex % 4 == 2) prevXRatio = 0.50;
                          if (prevIndex % 4 == 3) prevXRatio = 0.24;
                        }
                        final prevX = mapWidth * prevXRatio;

                        return SizedBox(
                          height: _rowHeight,
                          width: mapWidth,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Segment Path Line
                              if (index > 0)
                                CustomPaint(
                                  size: Size(mapWidth, _rowHeight),
                                  painter: _SegmentPathPainter(
                                    startPoint: Offset(prevX, -_rowHeight / 2),
                                    endPoint: Offset(currentX, currentY),
                                    pathColor: levelRank.primaryColor,
                                  ),
                                ),

                              // Rank Milestone Banner
                              if (isMilestone)
                                Positioned(
                                  left: 20,
                                  top: 0,
                                  right: 20,
                                  child: _buildRankMilestoneBanner(context, levelRank, levelNum),
                                ),

                              // Level Node Widget
                              Positioned(
                                left: currentX - 34,
                                top: currentY - 34,
                                child: _OptimizedLevelNodeWidget(
                                  level: updatedLevel,
                                  isUnlocked: isUnlocked,
                                  isCompleted: isCompleted,
                                  rankColor: levelRank.primaryColor,
                                  pulseAnimation: _pulseController,
                                  onTap: () => _showLevelDetails(updatedLevel, isUnlocked),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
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
            color: rank.primaryColor.withOpacity(0.35),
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
                fontSize: 10.5,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentPathPainter extends CustomPainter {
  final Offset startPoint;
  final Offset endPoint;
  final Color pathColor;

  _SegmentPathPainter({
    required this.startPoint,
    required this.endPoint,
    required this.pathColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = pathColor.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(startPoint.dx, startPoint.dy);
    final controlY = (startPoint.dy + endPoint.dy) / 2;
    path.cubicTo(
      startPoint.dx, controlY,
      endPoint.dx, controlY,
      endPoint.dx, endPoint.dy,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SegmentPathPainter oldDelegate) {
    return oldDelegate.startPoint != startPoint ||
        oldDelegate.endPoint != endPoint ||
        oldDelegate.pathColor != pathColor;
  }
}

class _OptimizedLevelNodeWidget extends StatelessWidget {
  final AdventureLevel level;
  final bool isUnlocked;
  final bool isCompleted;
  final Color rankColor;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  const _OptimizedLevelNodeWidget({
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

    if (isCurrentPlayable) {
      return AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, child) {
          final scale = 1.0 + (pulseAnimation.value * 0.08);
          return Transform.scale(
            scale: scale,
            child: _buildNodeBody(context, isCurrentPlayable: true),
          );
        },
      );
    }

    return _buildNodeBody(context, isCurrentPlayable: false);
  }

  Widget _buildNodeBody(BuildContext context, {required bool isCurrentPlayable}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Node Circle with 3D Convex Gradient
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: !isUnlocked
                  ? LinearGradient(colors: [Colors.grey.shade400, Colors.grey.shade600])
                  : (isCompleted
                      ? LinearGradient(colors: [rankColor, rankColor.withOpacity(0.85)])
                      : (isCurrentPlayable
                          ? const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)])
                          : LinearGradient(colors: [Colors.white, Colors.grey.shade100]))),
              border: Border.all(
                color: !isUnlocked
                    ? Colors.grey.shade500
                    : (isCurrentPlayable ? Colors.white : rankColor),
                width: isCurrentPlayable ? 3.5 : 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isCurrentPlayable ? const Color(0xFFF59E0B) : (isUnlocked ? rankColor : Colors.black)).withOpacity(isCurrentPlayable ? 0.5 : 0.25),
                  blurRadius: isCurrentPlayable ? 14 : 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: _buildNodeContent(isCurrentPlayable),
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
                  size: 12,
                  color: idx < level.stars ? const Color(0xFFFBBF24) : Colors.grey.shade400,
                );
              }),
            )
          else if (isCurrentPlayable)
            // Floating "NEXT ➔" Amber Tag for Active Playable Level
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEA580C),
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'PLAY ➔',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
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
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                'Lvl ${level.levelNumber}',
                style: AppTheme.numericTextStyle.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNodeContent(bool isCurrentPlayable) {
    if (!isUnlocked) {
      return const Icon(Icons.lock_rounded, color: Colors.white, size: 24);
    }

    if (level.type == LevelType.boss) {
      return Icon(
        Icons.workspace_premium_rounded,
        color: (isCompleted || isCurrentPlayable) ? Colors.white : AppColors.errorRed,
        size: 32,
      );
    }

    if (level.type == LevelType.reward) {
      return Icon(
        Icons.card_giftcard_rounded,
        color: (isCompleted || isCurrentPlayable) ? Colors.white : AppColors.rewardGold,
        size: 28,
      );
    }

    return Text(
      '${level.levelNumber}',
      style: AppTheme.numericTextStyle.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: (isCompleted || isCurrentPlayable) ? Colors.white : rankColor,
      ),
    );
  }
}
