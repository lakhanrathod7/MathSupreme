import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/math_trick.dart';
import '../../../../core/models/trick_progress.dart';
import '../../../../core/providers/trick_progress_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/visual_explanations/visual_explanation_widget.dart';

class TrickDetailScreen extends ConsumerStatefulWidget {
  final MathTrick trick;

  const TrickDetailScreen({
    super.key,
    required this.trick,
  });

  @override
  ConsumerState<TrickDetailScreen> createState() => _TrickDetailScreenState();
}

class _TrickDetailScreenState extends ConsumerState<TrickDetailScreen> {
  int _activeStepIndex = 0;

  @override
  Widget build(BuildContext context) {
    final trick = widget.trick;
    final user = ref.watch(userProvider);
    final isDark = user.isDarkMode;
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    final progressMap = ref.watch(trickProgressProvider);
    final trickProgress = progressMap[trick.id] ?? TrickProgress(trickId: trick.id);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(trick.title),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: trickProgress.status.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: trickProgress.status.color),
            ),
            child: Row(
              children: [
                Icon(trickProgress.status.icon, size: 14, color: trickProgress.status.color),
                const SizedBox(width: 4),
                Text(
                  trickProgress.status.displayName,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: trickProgress.status.color,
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
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION 1: TITLE, CATEGORY, DIFFICULTY, TIME ESTIMATE
                Neumorphic3DCard(
                  gradientColors: [trick.category.color, Color.lerp(trick.category.color, Colors.black, 0.25)!],
                  borderRadius: 24,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              trick.collection.displayName,
                              style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w900),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '● ${trick.difficulty.displayName}',
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.timer_outlined, size: 11, color: Colors.white),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${trick.estimatedLearningTimeMinutes} min',
                                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        trick.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: [Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3)],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trick.shortDescription,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // SECTION 2: CLEAR ONE-LINE SUMMARY OF THE SHORTCUT
                _buildSectionHeader('1. Core Shortcut Rule', Icons.flash_on_rounded, const Color(0xFF2563EB), textThemeColor),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.5), width: 1.5),
                  ),
                  child: Text(
                    trick.ruleOrShortcut,
                    style: AppTheme.numericTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF2563EB),
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // SECTION 3: WHEN TO USE THIS TECHNIQUE
                _buildSectionHeader('2. When to Use', Icons.check_circle_rounded, const Color(0xFF10B981), textThemeColor),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                  ),
                  child: Text(
                    trick.whenToUse,
                    style: TextStyle(fontSize: 12.5, color: textThemeColor, height: 1.3, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 22),

                // SECTION 4: WHEN NOT TO USE IT
                _buildSectionHeader('3. When NOT to Use', Icons.cancel_rounded, const Color(0xFFEF4444), textThemeColor),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                  ),
                  child: Text(
                    trick.whenNotToUse,
                    style: TextStyle(fontSize: 12.5, color: textThemeColor, height: 1.3, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 22),

                // SECTION 5: INTERACTIVE VISUAL DEMONSTRATION
                _buildSectionHeader('4. Visual Demonstration', Icons.auto_awesome_rounded, const Color(0xFF8B5CF6), textThemeColor),
                const SizedBox(height: 10),
                VisualExplanationWidget(trick: trick),
                const SizedBox(height: 22),

                // SECTION 6: STEP-BY-STEP EXPLANATION WITH ANIMATED HIGHLIGHTS
                _buildSectionHeader('5. Step-by-Step Guide', Icons.format_list_numbered_rounded, const Color(0xFFEA580C), textThemeColor),
                const SizedBox(height: 10),
                Column(
                  children: List.generate(trick.stepByStepExplanation.length, (idx) {
                    final step = trick.stepByStepExplanation[idx];
                    final isActive = _activeStepIndex == idx;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () => setState(() => _activeStepIndex = idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF2563EB).withOpacity(0.15)
                                : (isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03)),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isActive ? const Color(0xFF2563EB) : (isDark ? Colors.white12 : Colors.black12),
                              width: isActive ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: isActive ? const Color(0xFF2563EB) : (isDark ? Colors.white24 : Colors.black26),
                                child: Text(
                                  '${step.stepNumber}',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(step.title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: textThemeColor)),
                                    const SizedBox(height: 2),
                                    Text(step.description, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : AppColors.secondaryText, height: 1.25)),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isDark ? Colors.black26 : Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        step.exampleCalculation,
                                        style: AppTheme.numericTextStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w800, color: const Color(0xFF2563EB)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 22),

                // SECTION 7: WORKED EXAMPLES
                _buildSectionHeader('6. Worked Examples', Icons.school_rounded, const Color(0xFF059669), textThemeColor),
                const SizedBox(height: 10),
                Column(
                  children: trick.workedExamples.map((example) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Problem: ${example.problem}', style: AppTheme.numericTextStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF2563EB))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                child: Text('Ans: ${example.finalAnswer}', style: AppTheme.numericTextStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w900, color: const Color(0xFF10B981))),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(),
                          const SizedBox(height: 6),
                          ...example.steps.map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.arrow_right_rounded, size: 16, color: Color(0xFF2563EB)),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(s, style: TextStyle(fontSize: 12, color: textThemeColor, fontWeight: FontWeight.w600))),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // SECTION 8: WHY THE TECHNIQUE WORKS (MATHEMATICAL EXPLANATION)
                _buildSectionHeader('7. Why It Works (Mathematical Proof)', Icons.functions_rounded, const Color(0xFFD97706), textThemeColor),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFD97706).withOpacity(0.4)),
                  ),
                  child: Text(
                    trick.mathematicalExplanation,
                    style: TextStyle(fontSize: 12.5, color: textThemeColor, height: 1.35, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 22),

                // SECTION 9: COMMON MISTAKES AND HOW TO AVOID THEM
                _buildSectionHeader('8. Common Mistakes to Avoid', Icons.warning_amber_rounded, const Color(0xFFEF4444), textThemeColor),
                const SizedBox(height: 8),
                Column(
                  children: trick.commonMistakes.map((mistake) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.report_problem_outlined, size: 16, color: Color(0xFFEF4444)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(mistake, style: TextStyle(fontSize: 12, color: textThemeColor, height: 1.25))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // SECTION 10: MEMORY SUMMARY CORE RULE
                _buildSectionHeader('9. Memory Summary Rule', Icons.psychology_rounded, const Color(0xFF10B981), textThemeColor),
                const SizedBox(height: 8),
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF059669), Color(0xFF10B981)],
                  borderRadius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          trick.coreMemoryRule,
                          style: AppTheme.numericTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // SECTION 11: PROMINENT PRACTICE THIS TRICK ACTION BUTTON
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 22,
                  height: 56,
                  onTap: () {
                    context.push('/tricks/practice', extra: trick);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 26),
                      SizedBox(width: 10),
                      Text(
                        'PRACTICE THIS TRICK 🚀',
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
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color, Color textThemeColor) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: textThemeColor,
          ),
        ),
      ],
    );
  }
}
