import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class TableDetailScreen extends StatelessWidget {
  final int tableNumber;

  const TableDetailScreen({
    super.key,
    required this.tableNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Table of $tableNumber'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Clean Header Card
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF172554)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Multiplication Table of $tableNumber',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$tableNumber × 10 = ${tableNumber * 10}',
                            style: AppTheme.numericTextStyle.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.quiz_outlined, size: 18),
                            label: const Text('Practice Quiz'),
                            onPressed: () {
                              context.push('/gameplay', extra: {
                                'topic': 'Multiplication Tables (1–20)',
                                'tableNumber': tableNumber,
                                'mode': 'practice',
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.rewardGold,
                              foregroundColor: AppColors.darkNavy,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.timer_outlined, size: 18, color: Colors.white),
                            label: const Text('60s Speed Game', style: TextStyle(color: Colors.white)),
                            onPressed: () {
                              context.push('/gameplay', extra: {
                                'topic': 'Multiplication Tables (1–20)',
                                'tableNumber': tableNumber,
                                'mode': 'timed',
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Clean Rows 1 to 20
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 20,
                  itemBuilder: (context, index) {
                    final multiplier = index + 1;
                    final result = tableNumber * multiplier;
                    final isEvenRow = index % 2 == 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: isEvenRow
                            ? Theme.of(context).cardTheme.color
                            : (Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkBackground.withOpacity(0.5)
                                : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            alignment: Alignment.center,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$tableNumber',
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text('×', style: TextStyle(fontSize: 18, color: AppColors.secondaryText)),
                          const SizedBox(width: 12),
                          Text(
                            '$multiplier',
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          const Text('=', style: TextStyle(fontSize: 18, color: AppColors.secondaryText)),
                          const SizedBox(width: 16),
                          Text(
                            '$result',
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ],
                      ),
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
}
