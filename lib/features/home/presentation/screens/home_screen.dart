import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/illustrations_3d.dart';
import '../../../../core/shared_widgets/math_background.dart';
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
    _pageController = PageController(initialPage: _virtualInitialPage, viewportFraction: 0.98);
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
        titleSpacing: 20,
        title: Row(
          children: [
            // Appbar M Logo Image
            Image.asset(
              'assets/images/appbar_m_logo.png',
              width: 36,
              height: 36,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF9333EA)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'M',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'MathSupreme',
                  style: AppTheme.numericTextStyle.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.darkNavy,
                    letterSpacing: -0.5,
                  ),
                ),
                const Text(
                  'Learn • Play • Master',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Streak Counter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFDBA74).withOpacity(0.5), width: 1),
            ),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 4),
                Text(
                  '${user.streak} Days',
                  style: AppTheme.numericTextStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: const Color(0xFFEA580C),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Dark and Light Theme Toggle Option (Replaced Settings Icon)
          GestureDetector(
            onTap: () => notifier.toggleDarkMode(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFFDE68A),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.wb_sunny_rounded,
                    size: 16,
                    color: !isDark ? const Color(0xFFD97706) : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.nightlight_round,
                    size: 16,
                    color: isDark ? const Color(0xFF818CF8) : Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
        ],
      ),

      // 3D GLOWING CONVEX FLOATING ACTION BUTTON
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF818CF8), Color(0xFF6366F1), Color(0xFF4F46E5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white.withOpacity(0.6), width: 2.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4F46E5).withOpacity(0.5),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => context.push('/adventure'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
          child: const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 28),
        ),
      ),

      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. AUTO-SCROLLING 3D HERO BANNERS
                Column(
                  children: [
                    SizedBox(
                      height: 165,
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: (idx) {
                          setState(() {
                            _currentPage = idx % 3;
                          });
                        },
                        itemBuilder: (context, virtualIdx) {
                          final realIdx = virtualIdx % 3;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _buildBannerItem(context, realIdx),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Page Indicator Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final isSelected = _currentPage == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isSelected ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF4534E7) : AppColors.lightBorder,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 2. QUICK PRACTICE SECTION
                _buildSectionHeader(
                  context,
                  title: 'Quick Practice',),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _build3DQuickAction(context, label: 'Addition', iconType: 'icon_plus_3d', color: const Color(0xFF2563EB), bg: const Color(0xFFDBEAFE), topic: 'Addition'),
                    _build3DQuickAction(context, label: 'Subtract', iconType: 'icon_minus_3d', color: const Color(0xFFE11D48), bg: const Color(0xFFFCE7F3), topic: 'Subtraction'),
                    _build3DQuickAction(context, label: 'Multiply', iconType: 'icon_multiply_3d', color: const Color(0xFF059669), bg: const Color(0xFFD1FAE5), topic: 'Multiplication'),
                    _build3DQuickAction(context, label: 'Division', iconType: 'icon_divide_3d', color: const Color(0xFFEA580C), bg: const Color(0xFFFFEDD5), topic: 'Division'),
                  ],
                ),
                const SizedBox(height: 28),

                // 3. STUDY MODULES SECTION
                _buildSectionHeader(context, title: 'Study Modules'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Tables
                    Expanded(
                      child: _buildStudyModuleCard(
                        context,
                        title: 'Tables',
                        subtitle: '1 to 100 Grid',
                        iconWidget: const Icon(Icons.grid_on_rounded, color: Colors.white, size: 20),
                        gradientColors: [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)],
                        watermarkSymbol: '1 * 1',
                        onTap: () => context.push('/tables'),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Squares
                    Expanded(
                      child: _buildStudyModuleCard(
                        context,
                        title: 'Squares',
                        subtitle: '& Roots 1–100',
                        iconWidget: const Text('x²', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        gradientColors: [const Color(0xFFF97316), const Color(0xFFEA580C)],
                        watermarkSymbol: '√',
                        onTap: () => context.push('/squares'),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Tricks
                    Expanded(
                      child: _buildStudyModuleCard(
                        context,
                        title: 'Tricks',
                        subtitle: '6 Guides',
                        iconWidget: const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 20),
                        gradientColors: [const Color(0xFF0284C7), const Color(0xFF059669)],
                        watermarkSymbol: '🔬',
                        onTap: () => context.push('/tricks'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 4. SPECIAL GAME MODES SECTION WITH "Explore All ➔" ACTION HEADER
                _buildSectionHeader(
                  context,
                  title: 'Special Game Modes',
                  trailing: TextButton(
                    onPressed: () => context.push('/games'),
                    child: const Text('Explore All ➔', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
                const SizedBox(height: 12),

                // 4 Sleek 3D Special Game Mode Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: '2-Player Duel',
                        subtitle: 'Split-screen vs battle',
                        illustrationType: 'swords_3d',
                        bgImage: 'player_duel_background',
                        gradientColors: [const Color(0xFFEF4444), const Color(0xFFB91C1C)],
                        onTap: () => context.push('/duel'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: 'Survival',
                        subtitle: 'Sudden Death 3 hearts',
                        illustrationType: 'hearts_3d',
                        bgImage: 'survival_background',
                        gradientColors: [const Color(0xFFF59E0B), const Color(0xFFD97706)],
                        onTap: () => context.push('/survival'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: 'Zen Mode',
                        subtitle: 'Untimed practice',
                        illustrationType: 'zen_3d',
                        bgImage: 'zen_background',
                        gradientColors: [const Color(0xFF10B981), const Color(0xFF047857)],
                        onTap: () => context.push('/zen'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSpecialGameCard(
                        context,
                        title: 'Custom Quiz',
                        subtitle: 'Build custom tests',
                        illustrationType: 'target_3d',
                        bgImage: 'cystomquiz_background',
                        gradientColors: [const Color(0xFF2563EB), const Color(0xFF1D4ED8)],
                        onTap: () => context.push('/custom-quiz'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 80),
              ],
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
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 6),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, height: 1.1),
                  children: [
                    TextSpan(text: titlePrefix, style: const TextStyle(color: Colors.white)),
                    TextSpan(text: titleHighlight, style: const TextStyle(color: Color(0xFFFBBF24))),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 10.5),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: onTapButton,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: gradientColors.first,
                  elevation: 3,
                  shadowColor: Colors.black38,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: Text(buttonText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ],
          ),
          Positioned(
            right: -10,
            bottom: -10,
            child: Illustration3D(type: illustrationType, size: 95),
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
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
            ),
          ],
        ),
        ?trailing,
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
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 5),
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
                child: Illustration3D(type: iconType, size: 42),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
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
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.3), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 8,
            top: 4,
            child: Text(
              watermarkSymbol,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white.withOpacity(0.18),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: iconWidget,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          subtitle,
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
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
      height: 74,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.35), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/$bgImage.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                child: Row(
                  children: [
                    Illustration3D(type: illustrationType, size: 38),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(color: Colors.white70, fontSize: 10.5),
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
