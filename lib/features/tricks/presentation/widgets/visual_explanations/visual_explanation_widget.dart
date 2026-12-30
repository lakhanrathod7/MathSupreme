import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/models/math_trick.dart';
import '../../../../../core/theme/app_theme.dart';

class VisualExplanationWidget extends StatelessWidget {
  final MathTrick trick;

  const VisualExplanationWidget({
    super.key,
    required this.trick,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    switch (trick.visualType) {
      case VisualExplanationType.placeValueBlocks:
        return _buildPlaceValueBlocks(context, isDark);
      case VisualExplanationType.numberLineMovements:
        return _buildNumberLine(context, isDark);
      case VisualExplanationType.areaModel:
        return _buildAreaModel(context, isDark);
      case VisualExplanationType.diagonalArrows:
        return _buildDiagonalArrows(context, isDark);
      case VisualExplanationType.baseComplementDiagram:
        return _buildBaseComplement(context, isDark);
      case VisualExplanationType.percentageBars:
        return _buildPercentageBars(context, isDark);
      case VisualExplanationType.digitNeighbourArrows:
        return _buildDigitNeighbourArrows(context, isDark);
      case VisualExplanationType.stepHighlightGrid:
      default:
        return _buildStepHighlightGrid(context, isDark);
    }
  }

  // 1. PLACE VALUE BLOCKS (Addition)
  Widget _buildPlaceValueBlocks(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.view_column_rounded, size: 18.r, color: const Color(0xFF2563EB)),
              SizedBox(width: 6.w),
              Text(
                'Place Value Decomposition (47 + 38)',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBlockGroup('Tens (40 + 30)', '70', const Color(0xFF2563EB), '4 Tens + 3 Tens'),
              Text('+', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold)),
              _buildBlockGroup('Units (7 + 8)', '15', const Color(0xFF8B5CF6), '7 Units + 8 Units'),
              Text('=', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold)),
              _buildBlockGroup('Total Sum', '85', const Color(0xFF10B981), '70 + 15 = 85'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBlockGroup(String title, String value, Color color, String subtitle) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: color, width: 1.5.w),
          ),
          child: Text(
            value,
            style: AppTheme.numericTextStyle.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(title, style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // 2. NUMBER LINE MOVEMENTS (Subtraction)
  Widget _buildNumberLine(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.linear_scale_rounded, size: 18.r, color: const Color(0xFFE11D48)),
              SizedBox(width: 6.w),
              Text(
                'Number Line Difference (500 - 367)',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildJumpBadge('Start: 367', '+3 ➔ 370', const Color(0xFFE11D48)),
              _buildJumpBadge('Jump 2', '+30 ➔ 400', const Color(0xFFF59E0B)),
              _buildJumpBadge('Jump 3', '+100 ➔ 500', const Color(0xFF10B981)),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              'Total Distance Jumped: 3 + 30 + 100 = 133',
              style: AppTheme.numericTextStyle.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 12.sp,
                color: const Color(0xFF10B981),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJumpBadge(String step, String jump, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: color),
          ),
          child: Text(
            jump,
            style: AppTheme.numericTextStyle.copyWith(fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: color),
          ),
        ),
        SizedBox(height: 4.h),
        Text(step, style: TextStyle(fontSize: 9.5.sp, color: AppColors.secondaryText)),
      ],
    );
  }

  // 3. AREA MODEL (Distributive Multiplication / Squaring)
  Widget _buildAreaModel(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.grid_view_rounded, size: 18.r, color: const Color(0xFF8B5CF6)),
              SizedBox(width: 6.w),
              Text('Area Decomposition (23 × 14)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp)),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: const Color(0xFF8B5CF6)),
                  ),
                  child: Column(
                    children: [
                      Text('Area 1 (23 × 10)', style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4.h),
                      Text('230', style: AppTheme.numericTextStyle.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w900, color: const Color(0xFF8B5CF6))),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: const Color(0xFF059669)),
                  ),
                  child: Column(
                    children: [
                      Text('Area 2 (23 × 4)', style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4.h),
                      Text('92', style: AppTheme.numericTextStyle.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w900, color: const Color(0xFF059669))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text('Combined Area = 230 + 92 = 322', style: AppTheme.numericTextStyle.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  // 4. DIAGONAL ARROWS (Vedic Urdhva-Tiryagbhyam)
  Widget _buildDiagonalArrows(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.swap_calls_rounded, size: 18.r, color: const Color(0xFFD97706)),
              SizedBox(width: 6.w),
              Text('Vertical & Crosswise Diagram (23 × 14)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp)),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildVedicStep('Step 1: Vertical R', '3 × 4 = 12', 'Write 2, Carry 1', const Color(0xFF2563EB)),
              _buildVedicStep('Step 2: Crosswise', '(2×4)+(3×1)=11+1', 'Write 2, Carry 1', const Color(0xFFD97706)),
              _buildVedicStep('Step 3: Vertical L', '2 × 1 = 2+1', 'Write 3 ➔ 322', const Color(0xFF10B981)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVedicStep(String title, String calc, String note, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: color),
          ),
          child: Column(
            children: [
              Text(calc, style: AppTheme.numericTextStyle.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w900, color: color)),
              Text(note, style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Text(title, style: TextStyle(fontSize: 9.5.sp, color: AppColors.secondaryText)),
      ],
    );
  }

  // 5. BASE COMPLEMENT DIAGRAM (Vedic Nikhilam)
  Widget _buildBaseComplement(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.exposure_minus_1_rounded, size: 18.r, color: const Color(0xFF8B5CF6)),
              SizedBox(width: 6.w),
              Text('Base 100 Complement Diagram (98 × 97)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp)),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text('98  |  -02', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
                  Text('97  |  -03', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
                ],
              ),
              Icon(Icons.arrow_forward_rounded, size: 20.r, color: const Color(0xFF8B5CF6)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Left Part: 98 - 3 = 95', style: AppTheme.numericTextStyle.copyWith(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
                  Text('Right Part: (-2) × (-3) = 06', style: AppTheme.numericTextStyle.copyWith(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF10B981))),
                  SizedBox(height: 4.h),
                  Text('Combined = 9506', style: AppTheme.numericTextStyle.copyWith(fontSize: 13.5.sp, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 6. PERCENTAGE BARS (Percentage Techniques)
  Widget _buildPercentageBars(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bar_chart_rounded, size: 18.r, color: const Color(0xFF059669)),
              SizedBox(width: 6.w),
              Text('Percentage Breakdown (15% of 240)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp)),
            ],
          ),
          SizedBox(height: 14.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Row(
              children: [
                Expanded(
                  flex: 10,
                  child: Container(height: 16.h, color: const Color(0xFF2563EB)),
                ),
                Expanded(
                  flex: 5,
                  child: Container(height: 16.h, color: const Color(0xFF10B981)),
                ),
                Expanded(
                  flex: 85,
                  child: Container(height: 16.h, color: isDark ? Colors.white24 : Colors.black12),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildPercentBadge('10% = 24', const Color(0xFF2563EB)),
              _buildPercentBadge('5% = 12', const Color(0xFF10B981)),
              _buildPercentBadge('85% (Remaining)', isDark ? Colors.white60 : AppColors.secondaryText),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFF059669).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '15% Total = 24 + 12 = 36',
              style: AppTheme.numericTextStyle.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF059669),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentBadge(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  // 7. DIGIT NEIGHBOUR ARROWS (Trachtenberg System)
  Widget _buildDigitNeighbourArrows(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.alt_route_rounded, size: 18.r, color: const Color(0xFFEA580C)),
              SizedBox(width: 6.w),
              Text('Trachtenberg Digit + Neighbor (057 × 11)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp)),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTrachStep('Unit Digit', '7 + 0 = 7', const Color(0xFF2563EB)),
              _buildTrachStep('Tens Digit', '5 + 7 = 12 ➔ (2, c1)', const Color(0xFFEA580C)),
              _buildTrachStep('Hundreds Digit', '0 + 5 + 1 = 6', const Color(0xFF10B981)),
            ],
          ),
          SizedBox(height: 8.h),
          Text('Result = 627', style: AppTheme.numericTextStyle.copyWith(fontSize: 13.5.sp, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildTrachStep(String title, String math, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: color),
          ),
          child: Text(math, style: AppTheme.numericTextStyle.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w800, color: color)),
        ),
        SizedBox(height: 4.h),
        Text(title, style: TextStyle(fontSize: 9.5.sp, color: AppColors.secondaryText)),
      ],
    );
  }

  // 8. STEP HIGHLIGHT GRID (Default / Divisibility / Estimation)
  Widget _buildStepHighlightGrid(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 18.r, color: const Color(0xFF2563EB)),
              SizedBox(width: 6.w),
              Text('Step-by-Step Rule Visualization', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5.sp)),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            trick.coreMemoryRule,
            textAlign: TextAlign.center,
            style: AppTheme.numericTextStyle.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF2563EB),
            ),
          ),
        ],
      ),
    );
  }
}
