import 'package:flutter/material.dart';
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.view_column_rounded, size: 18, color: Color(0xFF2563EB)),
              SizedBox(width: 6),
              Text(
                'Place Value Decomposition (47 + 38)',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBlockGroup('Tens (40 + 30)', '70', const Color(0xFF2563EB), '4 Tens + 3 Tens'),
              const Text('+', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              _buildBlockGroup('Units (7 + 8)', '15', const Color(0xFF8B5CF6), '7 Units + 8 Units'),
              const Text('=', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Text(
            value,
            style: AppTheme.numericTextStyle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // 2. NUMBER LINE MOVEMENTS (Subtraction)
  Widget _buildNumberLine(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.linear_scale_rounded, size: 18, color: Color(0xFFE11D48)),
              SizedBox(width: 6),
              Text(
                'Number Line Difference (500 - 367)',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildJumpBadge('Start: 367', '+3 ➔ 370', const Color(0xFFE11D48)),
              _buildJumpBadge('Jump 2', '+30 ➔ 400', const Color(0xFFF59E0B)),
              _buildJumpBadge('Jump 3', '+100 ➔ 500', const Color(0xFF10B981)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Total Distance Jumped: 3 + 30 + 100 = 133',
              style: AppTheme.numericTextStyle.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 12.5,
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),
          child: Text(
            jump,
            style: AppTheme.numericTextStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w800, color: color),
          ),
        ),
        const SizedBox(height: 4),
        Text(step, style: const TextStyle(fontSize: 10, color: AppColors.secondaryText)),
      ],
    );
  }

  // 3. AREA MODEL (Distributive Multiplication / Squaring)
  Widget _buildAreaModel(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.grid_view_rounded, size: 18, color: Color(0xFF8B5CF6)),
              SizedBox(width: 6),
              Text('Area Decomposition (23 × 14)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF8B5CF6)),
                  ),
                  child: Column(
                    children: [
                      const Text('Area 1 (23 × 10)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('230', style: AppTheme.numericTextStyle.copyWith(fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFF8B5CF6))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF059669)),
                  ),
                  child: Column(
                    children: [
                      const Text('Area 2 (23 × 4)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('92', style: AppTheme.numericTextStyle.copyWith(fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFF059669))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Combined Area = 230 + 92 = 322', style: AppTheme.numericTextStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  // 4. DIAGONAL ARROWS (Vedic Urdhva-Tiryagbhyam)
  Widget _buildDiagonalArrows(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.swap_calls_rounded, size: 18, color: Color(0xFFD97706)),
              SizedBox(width: 6),
              Text('Vertical & Crosswise Diagram (23 × 14)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 14),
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
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),
          child: Column(
            children: [
              Text(calc, style: AppTheme.numericTextStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w900, color: color)),
              Text(note, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 10, color: AppColors.secondaryText)),
      ],
    );
  }

  // 5. BASE COMPLEMENT DIAGRAM (Vedic Nikhilam)
  Widget _buildBaseComplement(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.exposure_minus_1_rounded, size: 18, color: Color(0xFF8B5CF6)),
              SizedBox(width: 6),
              Text('Base 100 Complement Diagram (98 × 97)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: const [
                  Text('98  |  -02', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('97  |  -03', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const Icon(Icons.arrow_forward_rounded, color: Color(0xFF8B5CF6)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Left Part: 98 - 3 = 95', style: AppTheme.numericTextStyle.copyWith(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
                  Text('Right Part: (-2) × (-3) = 06', style: AppTheme.numericTextStyle.copyWith(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF10B981))),
                  const SizedBox(height: 4),
                  Text('Combined = 9506', style: AppTheme.numericTextStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w900)),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.bar_chart_rounded, size: 18, color: Color(0xFF059669)),
              SizedBox(width: 6),
              Text('Percentage Breakdown (15% of 240)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                Expanded(
                  flex: 10,
                  child: Container(
                    height: 24,
                    color: const Color(0xFF2563EB),
                    alignment: Alignment.center,
                    child: const Text('10% = 24', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Container(
                    height: 24,
                    color: const Color(0xFF10B981),
                    alignment: Alignment.center,
                    child: const Text('5% = 12', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
                Expanded(
                  flex: 85,
                  child: Container(
                    height: 24,
                    color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
                    alignment: Alignment.center,
                    child: const Text('Remaining 85%', style: TextStyle(fontSize: 9, color: AppColors.secondaryText)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text('15% Total = 24 + 12 = 36', style: AppTheme.numericTextStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w900, color: const Color(0xFF059669))),
        ],
      ),
    );
  }

  // 7. DIGIT NEIGHBOUR ARROWS (Trachtenberg System)
  Widget _buildDigitNeighbourArrows(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.alt_route_rounded, size: 18, color: Color(0xFFEA580C)),
              SizedBox(width: 6),
              Text('Trachtenberg Digit + Neighbor (057 × 11)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTrachStep('Unit Digit', '7 + 0 = 7', const Color(0xFF2563EB)),
              _buildTrachStep('Tens Digit', '5 + 7 = 12 ➔ (2, c1)', const Color(0xFFEA580C)),
              _buildTrachStep('Hundreds Digit', '0 + 5 + 1 = 6', const Color(0xFF10B981)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Result = 627', style: AppTheme.numericTextStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildTrachStep(String title, String math, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),
          child: Text(math, style: AppTheme.numericTextStyle.copyWith(fontSize: 11.5, fontWeight: FontWeight.w800, color: color)),
        ),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 10, color: AppColors.secondaryText)),
      ],
    );
  }

  // 8. STEP HIGHLIGHT GRID (Default / Divisibility / Estimation)
  Widget _buildStepHighlightGrid(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.auto_awesome_rounded, size: 18, color: Color(0xFF2563EB)),
              SizedBox(width: 6),
              Text('Step-by-Step Rule Visualization', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            trick.coreMemoryRule,
            textAlign: TextAlign.center,
            style: AppTheme.numericTextStyle.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF2563EB),
            ),
          ),
        ],
      ),
    );
  }
}
