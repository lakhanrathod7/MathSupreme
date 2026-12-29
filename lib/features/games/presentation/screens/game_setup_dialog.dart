import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/data/math_games_data.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

class GameSetupDialog extends StatefulWidget {
  final MathGameItem game;

  const GameSetupDialog({
    super.key,
    required this.game,
  });

  @override
  State<GameSetupDialog> createState() => _GameSetupDialogState();
}

class _GameSetupDialogState extends State<GameSetupDialog> {
  String _difficulty = 'Medium';
  int _questionCount = 10;
  int _timeLimit = 60;
  bool _useKeypad = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: Container(
        decoration: BoxDecoration(
          color: dialogBg,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 24.r,
              offset: Offset(0, 10.h),
            ),
          ],
          border: Border.all(
            color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
            width: 1.5.w,
          ),
        ),
        padding: EdgeInsets.all(20.r),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row with 3D Icon Badge
              Row(
                children: [
                  Neumorphic3DCard(
                    baseColor: widget.game.color,
                    borderRadius: 18.r,
                    height: 52.r,
                    width: 52.r,
                    child: Icon(widget.game.icon, color: Colors.white, size: 26.r),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.game.title,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w900,
                              color: textThemeColor,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          widget.game.description,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: isDark ? Colors.white70 : AppColors.secondaryText,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, size: 22.r),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Divider(color: isDark ? Colors.white12 : Colors.black12),
              SizedBox(height: 12.h),

              // Difficulty Selector
              Row(
                children: [
                  Icon(Icons.speed_rounded, size: 16.r, color: const Color(0xFF3B82F6)),
                  SizedBox(width: 6.w),
                  Text('Difficulty Level', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.sp, color: textThemeColor)),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: ['Easy', 'Medium', 'Hard'].map((diff) {
                  final isSelected = _difficulty == diff;
                  Color btnColor = const Color(0xFF10B981); // Easy
                  if (diff == 'Medium') btnColor = const Color(0xFF3B82F6);
                  if (diff == 'Hard') btnColor = const Color(0xFFEF4444);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: GestureDetector(
                        onTap: () => setState(() => _difficulty = diff),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          decoration: BoxDecoration(
                            color: isSelected ? btnColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: isSelected ? btnColor : Colors.transparent,
                              width: 1.5.w,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: btnColor.withOpacity(0.4),
                                      blurRadius: 8.r,
                                      offset: Offset(0, 3.h),
                                    )
                                  ]
                                : [],
                          ),
                          child: Text(
                            diff,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w900,
                              color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.h),

              // Question Count
              Row(
                children: [
                  Icon(Icons.quiz_rounded, size: 16.r, color: const Color(0xFF8B5CF6)),
                  SizedBox(width: 6.w),
                  Text('Question Count', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.sp, color: textThemeColor)),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: [5, 10, 15, 20].map((count) {
                  final isSelected = _questionCount == count;
                  const pillColor = Color(0xFF8B5CF6);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: GestureDetector(
                        onTap: () => setState(() => _questionCount = count),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          decoration: BoxDecoration(
                            color: isSelected ? pillColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: isSelected ? pillColor : Colors.transparent,
                              width: 1.5.w,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: pillColor.withOpacity(0.4),
                                      blurRadius: 8.r,
                                      offset: Offset(0, 3.h),
                                    )
                                  ]
                                : [],
                          ),
                          child: Text(
                            '$count',
                            textAlign: TextAlign.center,
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w900,
                              color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.h),

              // Time Limit
              Row(
                children: [
                  Icon(Icons.timer_rounded, size: 16.r, color: const Color(0xFFF59E0B)),
                  SizedBox(width: 6.w),
                  Text('Time Limit', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.sp, color: textThemeColor)),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: [30, 60, 90].map((sec) {
                  final isSelected = _timeLimit == sec;
                  const timerColor = Color(0xFFF59E0B);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: GestureDetector(
                        onTap: () => setState(() => _timeLimit = sec),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          decoration: BoxDecoration(
                            color: isSelected ? timerColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: isSelected ? timerColor : Colors.transparent,
                              width: 1.5.w,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: timerColor.withOpacity(0.4),
                                      blurRadius: 8.r,
                                      offset: Offset(0, 3.h),
                                    )
                                  ]
                                : [],
                          ),
                          child: Text(
                            '${sec}s',
                            textAlign: TextAlign.center,
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w900,
                              color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.h),

              // Input Mode Keypad Switch
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: widget.game.color,
                  title: Text(
                    'Custom Numeric Keypad',
                    style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800, color: textThemeColor),
                  ),
                  subtitle: Text(
                    'Default is 4 Multiple-Choice options',
                    style: TextStyle(fontSize: 10.5.sp, color: isDark ? Colors.white60 : AppColors.secondaryText),
                  ),
                  value: _useKeypad,
                  onChanged: (val) => setState(() => _useKeypad = val),
                ),
              ),
              SizedBox(height: 20.h),

              // 3D Neumorphic Start Game Button
              Neumorphic3DCard(
                gradientColors: [widget.game.color, widget.game.color.withOpacity(0.8)],
                borderRadius: 18.r,
                height: 52.h,
                onTap: () {
                  Navigator.pop(context);
                  context.push('/gameplay', extra: {
                    'mode': 'game',
                    'topic': widget.game.defaultTopic,
                    'difficulty': _difficulty,
                    'questionCount': _questionCount,
                    'timeLimit': _timeLimit,
                    'useKeypad': _useKeypad,
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26.r),
                    SizedBox(width: 8.w),
                    Text(
                      'START GAME ➔',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.sp,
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
            ],
          ),
        ),
      ),
    );
  }
}
