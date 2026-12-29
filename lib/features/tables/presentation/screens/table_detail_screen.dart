import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';

class TableDetailScreen extends ConsumerWidget {
  final int tableNumber;

  const TableDetailScreen({
    super.key,
    required this.tableNumber,
  });

  static const int _totalMultipliers = 20;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final isDark = user.isDarkMode;

    final foreground = isDark ? Colors.white : AppColors.darkNavy;
    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: foreground,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Table of $tableNumber',
          style: TextStyle(
            color: foreground,
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Play Random Quiz for Table $tableNumber',
            icon: Icon(
              Icons.sports_esports_rounded,
              color: foreground,
              size: 24.r,
            ),
            onPressed: () => _openTableQuiz(context, 'practice'),
          ),
          SizedBox(width: 6.w),
        ],
      ),

      body: MathBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SizedBox(height: 8.h),

              // 3D Neumorphic Start Random Quiz Banner
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 20.r,
                  height: 52.h,
                  onTap: () => _openTableQuiz(context, 'practice'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sports_esports_rounded, color: Colors.white, size: 22.r),
                      SizedBox(width: 8.w),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'PRACTICE TABLE $tableNumber RANDOM QUIZ 🎮',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                            shadows: const [
                              Shadow(color: Colors.black45, offset: Offset(0, 1.5), blurRadius: 3),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // Table heading
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Row(
                  children: [
                    Icon(
                      Icons.functions_rounded,
                      size: 20.r,
                      color: foreground,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Multiplication Grid',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '1–$_totalMultipliers',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.white60
                            : AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 10.h),

              // One equation per row
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 20.h),
                  itemCount: _totalMultipliers,
                  separatorBuilder: (_, __) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final multiplier = index + 1;
                    final result = tableNumber * multiplier;

                    return _buildEquationCard(
                      multiplier: multiplier,
                      result: result,
                      color: AppColors.getTable3DColor(index),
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

  // EQUATION CARD

  Widget _buildEquationCard({
    required int multiplier,
    required int result,
    required Color color,
  }) {
    return SizedBox(
      height: 60.h,
      child: Neumorphic3DCard(
        baseColor: color,
        borderRadius: 18.r,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            children: [
              // Step number
              Container(
                width: 32.r,
                height: 32.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '$multiplier',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              // Equation
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$tableNumber',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(
                            text: '  ×  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: '$multiplier',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(
                            text: '  =  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: '$result',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20.sp,
                        letterSpacing: 0.2,
                        shadows: const [
                          Shadow(
                            color: Colors.black26,
                            offset: Offset(0, 2),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              Icon(
                Icons.functions_rounded,
                size: 18.r,
                color: Colors.white.withOpacity(0.75),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // GAME NAVIGATION FOR SPECIFIC TABLE WITH RANDOM SHUFFLED QUESTIONS

  void _openTableQuiz(BuildContext context, String mode) {
    context.push(
      '/gameplay',
      extra: {
        'topic': 'Table of $tableNumber',
        'tableNumber': tableNumber,
        'mode': mode,
        'difficulty': 'Medium',
        'questionCount': 10,
      },
    );
  }
}
