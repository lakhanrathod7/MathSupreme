import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/illustrations_3d.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            // Appbar M Logo Image or Stylized Ribbon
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
                  'Learn • Practice • Excel',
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(20),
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
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/profile'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(80),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.4),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => context.push('/adventure'),
          backgroundColor: const Color(0xFF6366F1),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
          child: const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 26),
        ),
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HERO DAILY SPEED CHALLENGE BANNER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF312E81).withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text('🔥 ', style: TextStyle(fontSize: 10)),
                                Text(
                                  'Keep Going!',
                                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, height: 1.1),
                              children: const [
                                TextSpan(text: 'Daily Speed\n', style: TextStyle(color: Colors.white)),
                                TextSpan(text: 'Challenge', style: TextStyle(color: Color(0xFFFBBF24))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '10 Mixed Questions • Test speed\n& accuracy',
                            style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.2),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: () => context.push('/gameplay', extra: {'mode': 'daily'}),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF1E1B4B),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            ),
                            icon: const Text('Start', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            label: const Icon(Icons.arrow_forward_rounded, size: 16),
                          ),
                        ],
                      ),
                      Positioned(
                        right: -10,
                        bottom: -10,
                        child: const Illustration3D(type: 'trophy_3d', size: 180),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. QUICK PRACTICE SECTION (WITH 3D PNG SYMBOL ICONS & PIPE LINE ACCENT)
                _buildSectionHeader(
                  context,
                  title: 'Quick Practice',

                ),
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

                // 3. STUDY MODULES SECTION (WITH WATERMARK MATH SYMBOLS)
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
                        watermarkSymbol: '🤓',
                        onTap: () => context.push('/tricks'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 4. SPECIAL GAME MODES SECTION WITH BACKGROUND IMAGES & PIPE LINE ACCENT
                _buildSectionHeader(context, title: 'Special Game Modes'),
                const SizedBox(height: 12),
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
                        title: 'Custom Quiz',
                        subtitle: 'Build custom tests',
                        illustrationType: 'target_3d',
                        bgImage: 'cystomquiz_background',
                        gradientColors: [const Color(0xFF2563EB), const Color(0xFF1D4ED8)],
                        onTap: () => context.push('/custom-quiz'),
                      ),
                    ),
                    const SizedBox(width: 10),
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
                  ],
                ),
                const SizedBox(height: 28),

                // 5. MORE MINI-GAMES SECTION (WITH TINTED BACKGROUND COLORS & WATERMARK SYMBOLS)
                _buildSectionHeader(
                  context,
                  title: 'More Mini-Games',
                  trailing: TextButton(
                    onPressed: () => context.push('/games'),
                    child: const Text('Explore All ➔', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
                const SizedBox(height: 12),

                // 6 Cards Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.95,
                  children: [
                    _build3DMiniGameCard(
                      context,
                      title: 'Percentage Master',
                      subtitle: 'Calculate percentages, discounts & more!',
                      illustrationType: 'pie_chart_3d',
                      btnColor: const Color(0xFF2563EB),
                      topic: 'Percentage',
                      watermarkSymbol: '💯',
                    ),
                    _build3DMiniGameCard(
                      context,
                      title: 'Missing Number',
                      subtitle: 'Find the missing term in math sequences.',
                      illustrationType: 'question_box_3d',
                      btnColor: const Color(0xFF10B981),
                      topic: 'Missing Number',
                      watermarkSymbol: '⁉️',
                    ),
                    _build3DMiniGameCard(
                      context,
                      title: 'True or False',
                      subtitle: 'Is the equation correct?',
                      illustrationType: 'balance_scale_3d',
                      btnColor: const Color(0xFFEA580C),
                      topic: 'True/False',
                      watermarkSymbol: '🤷',
                    ),
                    _build3DMiniGameCard(
                      context,
                      title: 'Number Puzzle',
                      subtitle: 'Squaring, roots and numbers.',
                      illustrationType: 'math_puzzle_3d',
                      btnColor: const Color(0xFF8B5CF6),
                      topic: 'Squares',
                      watermarkSymbol: '🧩',
                    ),
                    _build3DMiniGameCard(
                      context,
                      title: 'Speed Rush (60s)',
                      subtitle: '60 seconds of maximum speed!',
                      illustrationType: 'stopwatch_3d',
                      btnColor: const Color(0xFF0D9488),
                      topic: 'Mental Maths',
                      watermarkSymbol: '🏃‍➡️ 🏃‍➡️ 🏃‍➡️',
                    ),
                    _build3DMiniGameCard(
                      context,
                      title: 'Mixed Maths Challenge',
                      subtitle: 'Random questions across all topics.',
                      illustrationType: 'dice_3d',
                      btnColor: const Color(0xFF1D4ED8),
                      topic: 'Mental Maths',
                      watermarkSymbol: '🎯',
                    ),
                  ],
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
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
        Material(
          color: bg,
          shape: const CircleBorder(),
          elevation: 2,
          shadowColor: color.withOpacity(0.3),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              context.push('/gameplay', extra: {
                'topic': topic,
                'mode': 'practice',
              });
            },
            child: Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              child: Illustration3D(type: iconType, size: 40),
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
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
      height: 70,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradientColors),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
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
              borderRadius: BorderRadius.circular(18),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Row(
                  children: [
                    Illustration3D(type: illustrationType, size: 36),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            subtitle,
                            style: const TextStyle(color: Colors.white70, fontSize: 10),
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

  Widget _build3DMiniGameCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String illustrationType,
    required Color btnColor,
    required String topic,
    required String watermarkSymbol,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? AppColors.darkCardSurface : btnColor.withOpacity(0.06);

    return Container(
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: btnColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: btnColor.withOpacity(isDark ? 0.2 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 12,
            top: 8,
            child: Text(
              watermarkSymbol,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: btnColor.withOpacity(0.14),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                context.push('/gameplay', extra: {
                  'topic': topic,
                  'mode': 'practice',
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Illustration3D(type: illustrationType, size: 55),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.secondaryText,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: btnColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Play',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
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
