import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/adventure_data.dart';
import '../../../../core/models/adventure_level.dart';
import '../../../../core/models/rank_system.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/adventure_background.dart';
import '../widgets/level_detail_sheet.dart';

class AdventureScreen extends ConsumerStatefulWidget {
  const AdventureScreen({super.key});

  @override
  ConsumerState<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends ConsumerState<AdventureScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rocketController;
  late AnimationController _themeToggleController;
  late ScrollController _scrollController;

  static const double _rowHeight = 120.0;

  // 7 3D Clay Color Palettes from Duel Screen Specification
  static const List<Map<String, Color>> _duel3DPalettes = [
    {'base': Color(0xFF7B39C9), 'highlight': Color(0xFF9B5CE6), 'shadow': Color(0xFF47197D)}, // Purple
    {'base': Color(0xFF149E73), 'highlight': Color(0xFF36C296), 'shadow': Color(0xFF0B664A)}, // Green
    {'base': Color(0xFF179BB0), 'highlight': Color(0xFF5CE0F5), 'shadow': Color(0xFF0C5E6B)}, // Cyan
    {'base': Color(0xFFE43B76), 'highlight': Color(0xFFFF7AA8), 'shadow': Color(0xFF941845)}, // Pink
    {'base': Color(0xFFF59E0B), 'highlight': Color(0xFFFBBF24), 'shadow': Color(0xFFB45309)}, // Real Gold
    {'base': Color(0xFF236AD6), 'highlight': Color(0xFF6BA4FF), 'shadow': Color(0xFF123C82)}, // Royal Blue
    {'base': Color(0xFFEB7A24), 'highlight': Color(0xFFFF8B4D), 'shadow': Color(0xFF99440B)}, // Orange
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Continuous 40s cycle for straight vertical flights
    _rocketController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();

    // Theme Toggle Button Spin & Pop Controller
    _themeToggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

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

  void _toggleThemeWithAnimation() {
    _themeToggleController.forward(from: 0.0);
    ref.read(userProvider.notifier).toggleDarkMode();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rocketController.dispose();
    _themeToggleController.dispose();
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

  void _showInfoHUDDialog(BuildContext context, RankInfo currentRank, int currentLevelNum, int totalStars) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    final rankLevelsCompleted = max(0, currentLevelNum - currentRank.startLevel);
    final totalInRank = currentRank.totalLevelsInRank;
    final levelsRemainingInRank = currentRank.endLevel - currentLevelNum + 1;
    final rankProgressRatio = (rankLevelsCompleted / totalInRank).clamp(0.0, 1.0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(
            color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Handle Bar
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Rank Header Info
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: currentRank.primaryColor.withOpacity(0.2),
                  child: Icon(currentRank.icon, color: currentRank.primaryColor, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentRank.fullRankTitle.toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          color: textThemeColor,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Level $currentLevelNum • $levelsRemainingInRank levels until promotion',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 3D Rank Progress Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [currentRank.primaryColor, currentRank.badgeColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: currentRank.primaryColor.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'RANK PROMOTION PROGRESS',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white70,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        '$rankLevelsCompleted/$totalInRank Lvl',
                        style: AppTheme.numericTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: rankProgressRatio,
                      minHeight: 10,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3D Stat Grid Cards (Matching App Design)
            Row(
              children: [
                Expanded(
                  child: _HUDStatBox(
                    icon: Icons.star_rounded,
                    label: 'Stars Earned',
                    value: '⭐ $totalStars',
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _HUDStatBox(
                    icon: Icons.military_tech_rounded,
                    label: 'Current Stage',
                    value: 'Lvl $currentLevelNum',
                    color: const Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3D Neumorphic Got It / Close Button
            Neumorphic3DCard(
              gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
              borderRadius: 20,
              height: 52,
              onTap: () => Navigator.pop(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'GOT IT!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. BASE BACKGROUND & MAP VIEWPORT
          AdventureBackground(
            child: SafeArea(
              child: Stack(
                children: [
                  // WINDING S-CURVE DASHED MAP
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final mapWidth = constraints.maxWidth;

                        return ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(top: 70, bottom: 40),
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

                            // Node X Position (Smooth S-curve trajectory)
                            double xRatio = 0.50;
                            if (index % 4 == 0) xRatio = 0.50;
                            if (index % 4 == 1) xRatio = 0.78;
                            if (index % 4 == 2) xRatio = 0.50;
                            if (index % 4 == 3) xRatio = 0.22;

                            final currentX = mapWidth * xRatio;
                            final currentY = _rowHeight / 2;

                            // Prev Node X Position for path segment
                            double prevXRatio = 0.50;
                            if (index > 0) {
                              final prevIndex = index - 1;
                              if (prevIndex % 4 == 0) prevXRatio = 0.50;
                              if (prevIndex % 4 == 1) prevXRatio = 0.78;
                              if (prevIndex % 4 == 2) prevXRatio = 0.50;
                              if (prevIndex % 4 == 3) prevXRatio = 0.22;
                            }
                            final prevX = mapWidth * prevXRatio;

                            final palette = _duel3DPalettes[index % _duel3DPalettes.length];

                            // Segment Path Coloring: Only colored if previous level is completed / segment unlocked!
                            final isSegmentUnlocked = isFirst || user.completedLevelIds.contains('adv_lvl_$index');
                            final pathColor = isSegmentUnlocked
                                ? palette['base']!
                                : const Color(0xFFCBD5E1);

                            // Path segment connects center to center, trimmed to stop outside node boundaries
                            final pathStart = Offset(prevX, -_rowHeight + 60.0);
                            final pathEnd = Offset(currentX, 60.0);

                            return SizedBox(
                              height: _rowHeight,
                              width: mapWidth,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // S-Curve Hyphen Dashed Line (Paints strictly OUTSIDE both level button bounds)
                                  if (index > 0)
                                    Positioned.fill(
                                      child: CustomPaint(
                                        painter: _SegmentPathPainter(
                                          startPoint: pathStart,
                                          endPoint: pathEnd,
                                          pathColor: pathColor,
                                          isUnlocked: isSegmentUnlocked,
                                        ),
                                      ),
                                    ),

                                  // Decorative Milestone Icons (Trophy / Chest along path)
                                  if (index % 3 == 1)
                                    Positioned(
                                      left: (currentX + prevX) / 2 - 12,
                                      top: 10,
                                      child: Icon(
                                        index % 6 == 1 ? Icons.emoji_events_rounded : Icons.card_giftcard_rounded,
                                        size: 20,
                                        color: isSegmentUnlocked ? const Color(0xFFD98A25) : const Color(0xFF94A3B8),
                                      ),
                                    ),

                                  // 3D Claymorphic Level Node Button (Sits cleanly in front)
                                  Positioned(
                                    left: currentX - 32,
                                    top: currentY - 32,
                                    child: _OptimizedLevelNodeWidget(
                                      level: updatedLevel,
                                      isUnlocked: isUnlocked,
                                      isCompleted: isCompleted,
                                      palette: palette,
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

              // 1. TOP-LEFT BACK ARROW WALKING GIF BUTTON (Exits Screen)
              Positioned(
                top: -5,
                left: 14,
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Image.asset(
                    'assets/back_arrow.gif',
                    width: 46,
                    height: 80,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.darkNavy, size: 20),
                    ),
                  ),
                ),
              ),

              // 2. TOP-RIGHT ANIMATED SUN / MOON THEME TOGGLE BUTTON (3D Spin & Scale Pop)
              Positioned(
                top: 12,
                right: 18,
                child: GestureDetector(
                  onTap: _toggleThemeWithAnimation,
                  child: AnimatedBuilder(
                    animation: _themeToggleController,
                    builder: (context, child) {
                      final spinValue = _themeToggleController.value * 2 * pi;
                      final scaleValue = 1.0 + (sin(_themeToggleController.value * pi) * 0.22);

                      return Transform.scale(
                        scale: scaleValue,
                        child: Transform.rotate(
                          angle: spinValue,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: isDark ? const Color(0x6660A5FA) : const Color(0x55F59E0B),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                              child: Image.asset(
                                isDark ? 'assets/images/moon.png' : 'assets/images/sun.png',
                                key: ValueKey(isDark),
                                width: 52,
                                height: 52,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // 3. BOTTOM-RIGHT FOX GIF INFO BUTTON (Shows Rank Info HUD)
              Positioned(
                bottom: 16,
                right: 5,
                child: GestureDetector(
                  onTap: () => _showInfoHUDDialog(context, currentRank, currentLevelNum, user.totalStarsEarned),
                  child: Image.asset(
                    'assets/fox.gif',
                    width: 75,
                    height: 175,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle),
                      child: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // 2. ABSOLUTE TOPMOST FULL-SCREEN ROCKET OVERLAY (Outside SafeArea = Zero Clipping!)
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _rocketController,
            builder: (context, child) {
              final progress = _rocketController.value;

              final showP1 = progress >= 0.00 && progress <= 0.35;
              final p1Progress = showP1 ? (progress / 0.35) : 0.0;

              final showP2 = progress >= 0.25 && progress <= 0.60;
              final p2Progress = showP2 ? ((progress - 0.25) / 0.35) : 0.0;

              final showP3 = progress >= 0.50 && progress <= 0.85;
              final p3Progress = showP3 ? ((progress - 0.50) / 0.35) : 0.0;

              final showP4 = progress >= 0.75 || progress <= 0.10;
              final p4Progress = progress >= 0.75
                  ? ((progress - 0.75) / 0.35)
                  : ((progress + 0.25) / 0.35);

              return LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Plane 1: Straight UP (Bottom to Top on Right)
                      if (showP1)
                        _buildLottieRocketOverlay(
                          constraints: constraints,
                          progress: p1Progress,
                          startPos: const Offset(0.76, 1.15),
                          endPos: const Offset(0.76, -0.15),
                          angle: -pi / 2, // Straight Up
                        ),

                      // Plane 2: Straight DOWN (Top to Bottom on Left)
                      if (showP2)
                        _buildLottieRocketOverlay(
                          constraints: constraints,
                          progress: p2Progress,
                          startPos: const Offset(0.18, -0.15),
                          endPos: const Offset(0.18, 1.15),
                          angle: pi / 2, // Straight Down
                        ),

                      // Plane 3: Diagonal Ascending (Bottom-Left to Top-Right)
                      if (showP3)
                        _buildLottieRocketOverlay(
                          constraints: constraints,
                          progress: p3Progress,
                          startPos: const Offset(-0.15, 0.85),
                          endPos: const Offset(1.15, 0.15),
                          angle: -pi / 6,
                        ),

                      // Plane 4: Diagonal Cross (Top-Left to Bottom-Right)
                      if (showP4)
                        _buildLottieRocketOverlay(
                          constraints: constraints,
                          progress: p4Progress,
                          startPos: const Offset(-0.15, 0.15),
                          endPos: const Offset(1.15, 0.85),
                          angle: pi / 6,
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    ],
  ),
);
  }

  Widget _buildLottieRocketOverlay({
    required BoxConstraints constraints,
    required double progress,
    required Offset startPos,
    required Offset endPos,
    required double angle,
  }) {
    final currentX = (startPos.dx + (endPos.dx - startPos.dx) * progress) * constraints.maxWidth;
    final currentY = (startPos.dy + (endPos.dy - startPos.dy) * progress) * constraints.maxHeight;

    return Positioned(
      left: currentX - 28,
      top: currentY - 28,
      child: Transform.rotate(
        angle: angle + pi / 4,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Lottie.asset(
            'assets/assetsrocket_fly.json.json',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Text('🚀', style: TextStyle(fontSize: 22));
            },
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// HUD STAT BOX COMPONENT (MATCHING APP UI 3D DESIGN)
// -----------------------------------------------------------------------------
class _HUDStatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _HUDStatBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withOpacity(0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTheme.numericTextStyle.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white60 : AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// S-CURVE HYPHEN-DASHED PATH PAINTER (WITH TRIMMING OUTSIDE BUTTON BOUNDARIES)
// -----------------------------------------------------------------------------
class _SegmentPathPainter extends CustomPainter {
  final Offset startPoint;
  final Offset endPoint;
  final Color pathColor;
  final bool isUnlocked;

  _SegmentPathPainter({
    required this.startPoint,
    required this.endPoint,
    required this.pathColor,
    required this.isUnlocked,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Clean, elegant dashed line (hyphen-like dashes - - - - -) following smooth S-curve
    final dashPaint = Paint()
      ..color = pathColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isUnlocked ? 3.5 : 2.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(startPoint.dx, startPoint.dy);

    // Compute sweeping horizontal cubic Bezier control points for smooth S-curve
    final dy = endPoint.dy - startPoint.dy;
    final control1 = Offset(startPoint.dx + (endPoint.dx - startPoint.dx) * 0.65, startPoint.dy + dy * 0.15);
    final control2 = Offset(endPoint.dx, startPoint.dy + dy * 0.85);

    path.cubicTo(
      control1.dx, control1.dy,
      control2.dx, control2.dy,
      endPoint.dx, endPoint.dy,
    );

    // Trim path so dashes STOP CLEANLY 36px outside both node circles and label tags
    final metrics = path.computeMetrics();
    for (var metric in metrics) {
      double distance = 36.0;
      final maxDistance = metric.length - 36.0;

      while (distance < maxDistance) {
        final drawLen = min(8.0, maxDistance - distance);
        final extractPath = metric.extractPath(distance, distance + drawLen);
        canvas.drawPath(extractPath, dashPaint);
        distance += 16;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentPathPainter oldDelegate) {
    return oldDelegate.startPoint != startPoint ||
        oldDelegate.endPoint != endPoint ||
        oldDelegate.pathColor != pathColor ||
        oldDelegate.isUnlocked != isUnlocked;
  }
}

// -----------------------------------------------------------------------------
// 3D CLAYMOPRHIC LEVEL NODE BUTTON WIDGET (WITH REAL 24K GOLD LUSTER FOR ACTIVE)
// -----------------------------------------------------------------------------
class _OptimizedLevelNodeWidget extends StatelessWidget {
  final AdventureLevel level;
  final bool isUnlocked;
  final bool isCompleted;
  final Map<String, Color> palette;
  final Color rankColor;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  // Real 24K Gold Luster Palette
  static const List<Color> _real24KGoldGradients = [
    Color(0xFFFFF7C2), // Specular Sun Flare
    Color(0xFFFBBF24), // 24K Gold
    Color(0xFFD97706), // Deep Amber Gold
    Color(0xFF92400E), // Bronze Base Shadow
  ];

  const _OptimizedLevelNodeWidget({
    required this.level,
    required this.isUnlocked,
    required this.isCompleted,
    required this.palette,
    required this.rankColor,
    required this.pulseAnimation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrentPlayable = isUnlocked && !isCompleted;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // "Get Started!" floating callout pill above current active focus level
          if (isCurrentPlayable)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFBBF24), width: 1.2),
                boxShadow: const [
                  BoxShadow(color: Color(0x33FBBF24), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('✨ ', style: TextStyle(fontSize: 9)),
                  Text(
                    'Get Started!',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ],
              ),
            ),

          // 3D Claymorphic Node Circle
          isCurrentPlayable
              ? AnimatedBuilder(
                  animation: pulseAnimation,
                  builder: (context, child) {
                    final scale = 1.0 + (pulseAnimation.value * 0.08);
                    return Transform.scale(
                      scale: scale,
                      child: _buildNodeCircle(context, isCurrentPlayable: true),
                    );
                  },
                )
              : _buildNodeCircle(context, isCurrentPlayable: false),

          const SizedBox(height: 4),

          // Terracotta-Red "PLAY ➔" 3D Pill Button or Pill Capsule Tag
          if (isCurrentPlayable)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3.5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66EF4444),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                'PLAY ➔',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.6,
                ),
              ),
            )
          else
            // Snug Pill Capsule Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2.5),
              decoration: BoxDecoration(
                color: isUnlocked
                    ? palette['base']!
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isUnlocked ? palette['highlight']! : const Color(0xFF94A3B8),
                  width: 1,
                ),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
                ],
              ),
              child: Text(
                'Lvl ${level.levelNumber}',
                style: AppTheme.numericTextStyle.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: isUnlocked ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNodeCircle(BuildContext context, {required bool isCurrentPlayable}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBase = isCurrentPlayable ? const Color(0xFFF59E0B) : (isUnlocked ? palette['base']! : const Color(0xFFCBD5E1));
    final activeHighlight = isCurrentPlayable ? const Color(0xFFFCD34D) : (isUnlocked ? palette['highlight']! : const Color(0xFFE2E8F0));
    final activeShadow = isCurrentPlayable ? const Color(0xFFD97706) : (isUnlocked ? palette['shadow']! : const Color(0xFF94A3B8));

    final canvasBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return Container(
      width: isCurrentPlayable ? 64 : 56,
      height: isCurrentPlayable ? 64 : 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: canvasBg, // Solid Opaque Masking Disk completely blocking path dashes behind node button!
        boxShadow: [
          BoxShadow(
            color: isCurrentPlayable
                ? const Color(0x88F59E0B)
                : activeBase.withOpacity(isUnlocked ? 0.45 : 0.2),
            blurRadius: isCurrentPlayable ? 16 : 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: activeShadow,
        ),
        child: Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: activeHighlight,
          ),
          child: Container(
            margin: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: isCurrentPlayable
                    ? _real24KGoldGradients
                    : [
                        Color.lerp(activeBase, Colors.white, 0.25)!,
                        activeBase,
                        Color.lerp(activeBase, Colors.black, 0.2)!,
                      ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 1.2,
              ),
            ),
            child: Center(
              child: isCurrentPlayable
                  ? Text(
                      '${level.levelNumber}',
                      style: AppTheme.numericTextStyle.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFF7F9FC),
                        shadows: const [
                          Shadow(color: Color(0x80000000), offset: Offset(0, 2.5), blurRadius: 4),
                        ],
                      ),
                    )
                  : (!isUnlocked
                      ? const Icon(Icons.lock_rounded, color: Colors.white, size: 22)
                      : Text(
                          '${level.levelNumber}',
                          style: AppTheme.numericTextStyle.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFF7F9FC),
                            shadows: const [
                              Shadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 3),
                            ],
                          ),
                        )),
            ),
          ),
        ),
      ),
    );
  }
}
