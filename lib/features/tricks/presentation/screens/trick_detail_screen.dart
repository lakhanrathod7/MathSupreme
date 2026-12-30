import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/math_trick.dart';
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(trick.title),
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION 1: TITLE, CATEGORY, DIFFICULTY, TIME ESTIMATE
                Neumorphic3DCard(
                  gradientColors: [trick.category.color, Color.lerp(trick.category.color, Colors.black, 0.25)!],
                  borderRadius: 24.r,
                  padding: EdgeInsets.all(18.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Text(
                              trick.collection.displayName,
                              style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w900),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Text(
                                  '● ${trick.difficulty.displayName}',
                                  style: TextStyle(color: Colors.white, fontSize: 9.5.sp, fontWeight: FontWeight.w900),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.timer_outlined, size: 11.r, color: Colors.white),
                                    SizedBox(width: 3.w),
                                    Text(
                                      '${trick.estimatedLearningTimeMinutes} min',
                                      style: TextStyle(color: Colors.white, fontSize: 9.5.sp, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        trick.title,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: const [Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3)],
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        trick.shortDescription,
                        style: TextStyle(color: Colors.white70, fontSize: 12.sp, height: 1.3),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // SECTION 2: CLEAR ONE-LINE SUMMARY OF THE SHORTCUT
                _buildSectionHeader('1. Core Shortcut Rule', Icons.flash_on_rounded, const Color(0xFF2563EB), textThemeColor),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.5), width: 1.5.w),
                  ),
                  child: Text(
                    trick.ruleOrShortcut,
                    style: AppTheme.numericTextStyle.copyWith(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF2563EB),
                      height: 1.3,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // SECTION 3: WHEN TO USE THIS TECHNIQUE
                _buildSectionHeader('2. When to Use', Icons.check_circle_rounded, const Color(0xFF10B981), textThemeColor),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                  ),
                  child: Text(
                    trick.whenToUse,
                    style: TextStyle(fontSize: 12.sp, color: textThemeColor, height: 1.3, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(height: 20.h),

                // SECTION 4: WHEN NOT TO USE IT
                _buildSectionHeader('3. When NOT to Use', Icons.cancel_rounded, const Color(0xFFEF4444), textThemeColor),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                  ),
                  child: Text(
                    trick.whenNotToUse,
                    style: TextStyle(fontSize: 12.sp, color: textThemeColor, height: 1.3, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(height: 20.h),

                // SECTION 5: INTERACTIVE VISUAL DEMONSTRATION
                _buildSectionHeader('4. Visual Demonstration', Icons.auto_awesome_rounded, const Color(0xFF8B5CF6), textThemeColor),
                SizedBox(height: 10.h),
                VisualExplanationWidget(trick: trick),
                SizedBox(height: 20.h),

                // SECTION 6: STEP-BY-STEP EXPLANATION WITH ANIMATED HIGHLIGHTS
                _buildSectionHeader('5. Step-by-Step Guide', Icons.format_list_numbered_rounded, const Color(0xFFEA580C), textThemeColor),
                SizedBox(height: 10.h),
                Column(
                  children: List.generate(trick.stepByStepExplanation.length, (idx) {
                    final step = trick.stepByStepExplanation[idx];
                    final isActive = _activeStepIndex == idx;

                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: GestureDetector(
                        onTap: () => setState(() => _activeStepIndex = idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF2563EB).withOpacity(0.15)
                                : (isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03)),
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(
                              color: isActive ? const Color(0xFF2563EB) : (isDark ? Colors.white12 : Colors.black12),
                              width: isActive ? 1.5.w : 1.0.w,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14.r,
                                backgroundColor: isActive ? const Color(0xFF2563EB) : (isDark ? Colors.white24 : Colors.black26),
                                child: Text(
                                  '${step.stepNumber}',
                                  style: TextStyle(color: Colors.white, fontSize: 11.5.sp, fontWeight: FontWeight.bold),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(step.title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.sp, color: textThemeColor)),
                                    SizedBox(height: 2.h),
                                    Text(step.description, style: TextStyle(fontSize: 11.5.sp, color: isDark ? Colors.white70 : AppColors.secondaryText, height: 1.25)),
                                    SizedBox(height: 6.h),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                      decoration: BoxDecoration(
                                        color: isDark ? Colors.black26 : Colors.white,
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Text(
                                        step.exampleCalculation,
                                        style: AppTheme.numericTextStyle.copyWith(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: const Color(0xFF2563EB)),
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
                SizedBox(height: 20.h),

                // SECTION 7: WORKED EXAMPLES
                _buildSectionHeader('6. Worked Examples', Icons.school_rounded, const Color(0xFF059669), textThemeColor),
                SizedBox(height: 10.h),
                Column(
                  children: trick.workedExamples.map((example) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  'Problem: ${example.problem}',
                                  style: AppTheme.numericTextStyle.copyWith(fontSize: 13.5.sp, fontWeight: FontWeight.w900, color: const Color(0xFF2563EB)),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.2), borderRadius: BorderRadius.circular(8.r)),
                                child: Text('Ans: ${example.finalAnswer}', style: AppTheme.numericTextStyle.copyWith(fontSize: 11.5.sp, fontWeight: FontWeight.w900, color: const Color(0xFF10B981))),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          const Divider(),
                          SizedBox(height: 4.h),
                          ...example.steps.map((s) => Padding(
                                padding: EdgeInsets.only(bottom: 4.h),
                                child: Row(
                                  children: [
                                    Icon(Icons.arrow_right_rounded, size: 16.r, color: const Color(0xFF2563EB)),
                                    SizedBox(width: 4.w),
                                    Expanded(child: Text(s, style: TextStyle(fontSize: 11.5.sp, color: textThemeColor, fontWeight: FontWeight.w600))),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 20.h),

                // SECTION 8: WHY THE TECHNIQUE WORKS (MATHEMATICAL EXPLANATION)
                _buildSectionHeader('7. Why It Works (Mathematical Proof)', Icons.functions_rounded, const Color(0xFFD97706), textThemeColor),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: const Color(0xFFD97706).withOpacity(0.4)),
                  ),
                  child: Text(
                    trick.mathematicalExplanation,
                    style: TextStyle(fontSize: 12.sp, color: textThemeColor, height: 1.35, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(height: 20.h),

                // SECTION 9: COMMON MISTAKES AND HOW TO AVOID THEM
                _buildSectionHeader('8. Common Mistakes to Avoid', Icons.warning_amber_rounded, const Color(0xFFEF4444), textThemeColor),
                SizedBox(height: 8.h),
                Column(
                  children: trick.commonMistakes.map((mistake) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.report_problem_outlined, size: 16.r, color: const Color(0xFFEF4444)),
                          SizedBox(width: 8.w),
                          Expanded(child: Text(mistake, style: TextStyle(fontSize: 11.5.sp, color: textThemeColor, height: 1.25))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 20.h),

                // SECTION 10: MEMORY SUMMARY CORE RULE
                _buildSectionHeader('9. Memory Summary Rule', Icons.psychology_rounded, const Color(0xFF10B981), textThemeColor),
                SizedBox(height: 8.h),
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF059669), Color(0xFF10B981)],
                  borderRadius: 20.r,
                  padding: EdgeInsets.all(14.r),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_rounded, color: Colors.white, size: 26.r),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          trick.coreMemoryRule,
                          style: AppTheme.numericTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w900,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),

                // SECTION 11: PROMINENT PRACTICE THIS TRICK ACTION BUTTON
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 22.r,
                  height: 52.h,
                  onTap: () {
                    context.push('/tricks/practice', extra: trick);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 24.r),
                      SizedBox(width: 8.w),
                      Text(
                        'PRACTICE THIS TRICK 🚀',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          shadows: const [
                            Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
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
        Icon(icon, size: 18.r, color: color),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w900,
            color: textThemeColor,
          ),
        ),
      ],
    );
  }
}
