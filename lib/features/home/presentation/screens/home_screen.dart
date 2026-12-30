import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/illustrations_3d.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/shared_widgets/sky_scene_theme_toggle.dart';
import '../../../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  static const int _virtualInitialPage = 3000;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _virtualInitialPage, viewportFraction: 1);
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final notifier = ref.read(userProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16.w,
        title: Row(
          children: [
            // Appbar Animated App Logo GIF
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: 40.r,
                height: 40.r,
                child: Image.asset(
                  'assets/logo_anim.gif',
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF9333EA)],
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'M',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 20.sp,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Math Supreme',
                      style: AppTheme.numericTextStyle.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : AppColors.darkNavy,
                        letterSpacing: -0.4,
                      ),
                      maxLines: 1,
                    ),
                  ),
                  Text(
                    'Learn • Play • Master',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColors.secondaryText,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Streak Counter
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            margin: EdgeInsets.only(right: 6.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: const Color(0xFFFDBA74).withOpacity(0.5), width: 1.w),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🔥', style: TextStyle(fontSize: 12.sp)),
                SizedBox(width: 3.w),
                Text(
                  '${user.streak}',
                  style: AppTheme.numericTextStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5.sp,
                    color: const Color(0xFFEA580C),
                  ),
                ),
              ],
            ),
          ),

          // Sky Scene Day/Night Theme Toggle
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: SkySceneThemeToggle(
              isDarkMode: isDark,
              onToggle: () => notifier.toggleDarkMode(),
            ),
          ),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final contentFitsScreen = constraints.maxHeight >= 680.h;
              return SingleChildScrollView(
                physics: contentFitsScreen
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                SizedBox(height: 10.h),

                // 1. AUTO-SCROLLING HERO PROMOTIONAL BANNER CAROUSEL
                SizedBox(
                  height: 142.h,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index % 4;
                      });
                    },
                    itemBuilder: (context, index) {
                      final realIndex = index % 4;
                      return _buildBannerItem(context, realIndex);
                    },
                  ),
                ),
                SizedBox(height: 6.h),

                // Smooth Page Indicator Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    final isSelected = _currentPage == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(horizontal: 3.w),
                      height: 5.h,
                      width: isSelected ? 18.w : 5.w,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryBlue : (isDark ? Colors.white24 : Colors.black12),
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 14.h),

                // 2. QUICK PRACTICE SECTION
                _buildSectionHeader(
                  context,
                  title: 'Quick Practice',
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(child: _build3DQuickAction(context, label: 'Addition', iconType: 'icon_plus_3d', color: const Color(0xFF2563EB), bg: const Color(0xFFDBEAFE), topic: 'Addition')),
                    Expanded(child: _build3DQuickAction(context, label: 'Subtract', iconType: 'icon_minus_3d', color: const Color(0xFFE11D48), bg: const Color(0xFFFCE7F3), topic: 'Subtraction')),
                    Expanded(child: _build3DQuickAction(context, label: 'Multiply', iconType: 'icon_multiply_3d', color: const Color(0xFF059669), bg: const Color(0xFFD1FAE5), topic: 'Multiplication')),
                    Expanded(child: _build3DQuickAction(context, label: 'Division', iconType: 'icon_divide_3d', color: const Color(0xFFEA580C), bg: const Color(0xFFFFEDD5), topic: 'Division')),
                  ],
                ),
                SizedBox(height: 16.h),

                // 3. STUDY MODULES SECTION
                _buildSectionHeader(context, title: 'Study Modules'),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    // Tables
                    Expanded(
                      child: _buildStudyModuleCard(
                        context,
                        title: 'Tables',
                        subtitle: '1 to 100 Grid',
                        iconWidget: Icon(Icons.grid_on_rounded, color: Colors.white, size: 20.r),
                        gradientColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                        watermarkSymbol: '1 * 1',
                        onTap: () => context.push('/tables'),
                      ),
                    ),
                    SizedBox(width: 8.w),

                    // Squares
                    Expanded(
                      child: _buildStudyModuleCard(
                        context,
                        title: 'Squares',
                        subtitle: '& Roots 1–100',
                        iconWidget: Text('x²', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                        gradientColors: const [Color(0xFFF97316), Color(0xFFEA580C)],
                        watermarkSymbol: '√',
                        onTap: () => context.push('/squares'),
                      ),
                    ),
                    SizedBox(width: 8.w),

                    // Tricks
                    Expanded(
                      child: _buildStudyModuleCard(
                        context,
                        title: 'Tricks',
                        subtitle: 'Guides',
                        iconWidget: Icon(Icons.lightbulb_rounded, color: Colors.white, size: 20.r),
                        gradientColors: const [Color(0xFF0284C7), Color(0xFF059669)],
                        watermarkSymbol: '🔬',
                        onTap: () => context.push('/tricks'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),

                // 4. SPECIAL GAME MODES SECTION WITH "Explore All ➔" ACTION HEADER
                _buildSectionHeader(
                  context,
                  title: 'Special Game Modes',
                  trailing: TextButton(
                    onPressed: () => context.push('/games'),
                    child: Text('Explore All ➔', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12.sp)),
                  ),
                ),
                SizedBox(height: 6.h),

                // 4 Sleek 3D Special Game Mode Cards (Compact 72h matching Image 1!)
                Row(
                  children: [
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: '2-Player Duel',
                        subtitle: 'Split-screen vs battle',
                        illustrationType: 'swords_3d',
                        bgImage: 'player_duel_background',
                        gradientColors: const [Color(0xFFEF4444), Color(0xFFB91C1C)],
                        onTap: () => context.push('/duel'),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: 'Survival',
                        subtitle: 'Sudden Death 3 hearts',
                        illustrationType: 'hearts_3d',
                        bgImage: 'survival_background',
                        gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
                        onTap: () => context.push('/survival'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: 'Zen Mode',
                        subtitle: 'Untimed practice',
                        illustrationType: 'zen_3d',
                        bgImage: 'zen_background',
                        gradientColors: const [Color(0xFF10B981), Color(0xFF047857)],
                        onTap: () => context.push('/zen'),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: 'Custom Quiz',
                        subtitle: 'Build custom tests',
                        illustrationType: 'target_3d',
                        bgImage: 'cystomquiz_background',
                        gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        onTap: () => context.push('/custom-quiz'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 80.h),
              ],
            ),
          );
        },
      ),
    ),
  ),
      floatingActionButton: GestureDetector(
        onTap: () => context.push('/adventure'),
        child: SizedBox(
          width: 90.r,
          height: 90.r,
          child: Image.asset(
            'assets/gaming_controller.gif',
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => Icon(
              Icons.sports_esports_rounded,
              color: Colors.white,
              size: 30.r,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBannerCard(
    BuildContext context, {
    required String badgeText,
    required String titlePrefix,
    required String titleHighlight,
    required String subtitle,
    required String buttonText,
    required String illustrationType,
    required List<Color> gradientColors,
    required VoidCallback onTapButton,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(color: Colors.white, fontSize: 9.5.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(fontSize: 15.5.sp, fontWeight: FontWeight.w900, height: 1.1),
                          children: [
                            TextSpan(text: titlePrefix, style: const TextStyle(color: Colors.white)),
                            TextSpan(text: titleHighlight, style: const TextStyle(color: Color(0xFFFBBF24))),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.white70, fontSize: 9.5.sp),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    ElevatedButton(
                      onPressed: onTapButton,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: gradientColors.first,
                        elevation: 3,
                        shadowColor: Colors.black38,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                      ),
                      child: Text(buttonText, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 70.w), // Space for right illustration
            ],
          ),
          Positioned(
            right: 2.w,
            bottom: -2.h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Illustration3D(type: illustrationType, size: 76.r),
                if (illustrationType == 'zen_3d')
                  Positioned.fill(
                    child: _ZenFallingLeavesOverlay(size: 76.r),
                  ),
                if (illustrationType == 'trophy_3d')
                  Positioned.fill(
                    child: _GoldSparklesOverlay(size: 76.r),
                  ),
                if (illustrationType == 'icon_tricks_3d')
                  Positioned.fill(
                    child: _ElectricSparksOverlay(size: 76.r),
                  ),
                if (illustrationType == 'swords_3d')
                  Positioned.fill(
                    child: _FieryEmbersOverlay(size: 76.r),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerItem(BuildContext context, int realIndex) {
    if (realIndex == 0) {
      return _buildHeroBannerCard(
        context,
        badgeText: '🔥 Keep Going!',
        titlePrefix: 'Daily Speed ',
        titleHighlight: 'Challenge',
        subtitle: '10 Mixed Questions • Test speed & accuracy',
        buttonText: 'Start ➔',
        illustrationType: 'trophy_3d',
        gradientColors: const [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
        onTapButton: () => context.push('/gameplay', extra: {'mode': 'daily'}),
      );
    } else if (realIndex == 1) {
      return _buildHeroBannerCard(
        context,
        badgeText: '⭐ Featured Technique',
        titlePrefix: 'Vedic Math ',
        titleHighlight: 'Shortcut',
        subtitle: 'Urdhva-Tiryagbhyam • Vertical & Crosswise',
        buttonText: 'Learn Trick ➔',
        illustrationType: 'icon_tricks_3d',
        gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
        onTapButton: () => context.push('/tricks'),
      );
    } else if (realIndex == 2) {
      return _buildHeroBannerCard(
        context,
        badgeText: '⚔️ Split-Screen VS',
        titlePrefix: '2-Player Duel ',
        titleHighlight: 'Battle',
        subtitle: 'Face-to-face territory battle with friends!',
        buttonText: 'Play Duel ➔',
        illustrationType: 'swords_3d',
        gradientColors: const [Color(0xFF881337), Color(0xFFBE123C), Color(0xFFE11D48)],
        onTapButton: () => context.push('/duel'),
      );
    } else {
      return _buildHeroBannerCard(
        context,
        badgeText: '🍃 Zero Pressure',
        titlePrefix: 'Zen Relaxed ',
        titleHighlight: 'Mode',
        subtitle: 'Untimed math practice with calming vibes.',
        buttonText: 'Relax & Play ➔',
        illustrationType: 'zen_3d',
        gradientColors: const [Color(0xFF047857), Color(0xFF0D9488), Color(0xFF10B981)],
        onTapButton: () => context.push('/zen'),
      );
    }
  }

  Widget _buildSectionHeader(BuildContext context, {required String title, Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 4.w,
              height: 18.h,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                  ),
            ),
          ],
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _build3DQuickAction(
    BuildContext context, {
    required String label,
    required String iconType,
    required Color color,
    required Color bg,
    required String topic,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 54.r,
          height: 54.r,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.w),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 10.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                context.push('/gameplay', extra: {
                  'topic': topic,
                  'mode': 'practice',
                });
              },
              child: Center(
                child: Illustration3D(type: iconType, size: 34.r),
              ),
            ),
          ),
        ),
        SizedBox(height: 4.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudyModuleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Widget iconWidget,
    required List<Color> gradientColors,
    required String watermarkSymbol,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 96.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.3), width: 1.5.w),
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.35),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 6.w,
            top: 2.h,
            child: Text(
              watermarkSymbol,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white.withOpacity(0.18),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18.r),
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.all(10.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: iconWidget,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5.sp),
                            maxLines: 1,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(color: Colors.white70, fontSize: 9.5.sp),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialGameCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String illustrationType,
    required String bgImage,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 72.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.35), width: 1.5.w),
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.35),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background Texture Image with Blend Opacity
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18.r),
              child: Image.asset(
                'assets/images/$bgImage.png',
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(0.35),
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            ),
          ),

          // Content Layout
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18.r),
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                child: Row(
                  children: [
                    Illustration3D(type: illustrationType, size: 38.r),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              title,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13.sp,
                                shadows: const [
                                  Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                                ],
                              ),
                              maxLines: 1,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZenFallingLeavesOverlay extends StatefulWidget {
  final double size;

  const _ZenFallingLeavesOverlay({
    required this.size,
  });

  @override
  State<_ZenFallingLeavesOverlay> createState() => _ZenFallingLeavesOverlayState();
}

class _ZenFallingLeavesOverlayState extends State<_ZenFallingLeavesOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  static const List<Map<String, double>> _leafSeeds = [
    {'x': 0.15, 'speed': 1.0, 'delay': 0.0, 'scale': 0.7, 'sway': 1.2},
    {'x': 0.45, 'speed': 0.8, 'delay': 0.2, 'scale': 0.9, 'sway': -1.5},
    {'x': 0.75, 'speed': 1.1, 'delay': 0.5, 'scale': 0.6, 'sway': 1.0},
    {'x': 0.30, 'speed': 0.9, 'delay': 0.7, 'scale': 0.8, 'sway': -1.1},
    {'x': 0.85, 'speed': 1.2, 'delay': 0.3, 'scale': 0.75, 'sway': 1.4},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size + 10,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;

          return Stack(
            clipBehavior: Clip.none,
            children: _leafSeeds.map((seed) {
              final adjustedProgress = (progress * seed['speed']! + seed['delay']!) % 1.0;
              final y = adjustedProgress * (widget.size + 10);
              final x = seed['x']! * widget.size + sin(adjustedProgress * pi * 4) * 8 * seed['sway']!;
              final opacity = (1.0 - adjustedProgress).clamp(0.2, 0.9);
              final rotation = adjustedProgress * pi * 2 * seed['sway']!;

              return Positioned(
                left: x,
                top: y - 70,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.rotate(
                    angle: rotation,
                    child: Transform.scale(
                      scale: seed['scale']!,
                      child: Text(
                        '🍁',
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _GoldSparklesOverlay extends StatefulWidget {
  final double size;
  const _GoldSparklesOverlay({required this.size});
  @override
  State<_GoldSparklesOverlay> createState() => _GoldSparklesOverlayState();
}

class _GoldSparklesOverlayState extends State<_GoldSparklesOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  static const List<Map<String, double>> _seeds = [
    {'x': 0.10, 'y': 0.20, 'speed': 1.0, 'scale': 0.75},
    {'x': 0.70, 'y': 0.15, 'speed': 0.8, 'scale': 0.90},
    {'x': 0.85, 'y': 0.60, 'speed': 1.2, 'scale': 0.65},
    {'x': 0.20, 'y': 0.70, 'speed': 0.9, 'scale': 0.80},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          return Stack(
            children: _seeds.map((seed) {
              final p = (progress * seed['speed']!) % 1.0;
              final opacity = sin(p * pi).clamp(0.1, 0.95);
              final y = seed['y']! * widget.size - sin(p * pi) * 12;

              return Positioned(
                left: seed['x']! * widget.size,
                top: y,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: seed['scale']!,
                    child: Text('✨', style: TextStyle(fontSize: 12.sp)),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _ElectricSparksOverlay extends StatefulWidget {
  final double size;
  const _ElectricSparksOverlay({required this.size});
  @override
  State<_ElectricSparksOverlay> createState() => _ElectricSparksOverlayState();
}

class _ElectricSparksOverlayState extends State<_ElectricSparksOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  static const List<Map<String, double>> _seeds = [
    {'x': 0.20, 'y': 0.15, 'speed': 1.3},
    {'x': 0.75, 'y': 0.30, 'speed': 1.0},
    {'x': 0.10, 'y': 0.65, 'speed': 1.1},
    {'x': 0.80, 'y': 0.75, 'speed': 0.9},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          return Stack(
            children: _seeds.map((seed) {
              final p = (progress * seed['speed']!) % 1.0;
              final opacity = (1.0 - sin(p * pi)).clamp(0.2, 0.95);

              return Positioned(
                left: seed['x']! * widget.size,
                top: seed['y']! * widget.size,
                child: Opacity(
                  opacity: opacity,
                  child: Text('⚡', style: TextStyle(fontSize: 11.sp)),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _FieryEmbersOverlay extends StatefulWidget {
  final double size;
  const _FieryEmbersOverlay({required this.size});
  @override
  State<_FieryEmbersOverlay> createState() => _FieryEmbersOverlayState();
}

class _FieryEmbersOverlayState extends State<_FieryEmbersOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  static const List<Map<String, double>> _seeds = [
    {'x': 0.15, 'speed': 1.1, 'delay': 0.0},
    {'x': 0.50, 'speed': 0.9, 'delay': 0.3},
    {'x': 0.80, 'speed': 1.2, 'delay': 0.6},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          return Stack(
            children: _seeds.map((seed) {
              final p = (progress * seed['speed']! + seed['delay']!) % 1.0;
              final y = (1.0 - p) * widget.size;
              final opacity = sin(p * pi).clamp(0.2, 0.9);

              return Positioned(
                left: seed['x']! * widget.size + sin(p * pi * 2) * 5,
                top: y,
                child: Opacity(
                  opacity: opacity,
                  child: Text('🔥', style: TextStyle(fontSize: 10.sp)),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
