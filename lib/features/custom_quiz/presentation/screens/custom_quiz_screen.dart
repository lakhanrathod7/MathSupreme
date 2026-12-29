import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';
import '../../../../core/theme/app_theme.dart';

class CustomQuizScreen extends StatefulWidget {
  const CustomQuizScreen({super.key});

  @override
  State<CustomQuizScreen> createState() => _CustomQuizScreenState();
}

class _CustomQuizScreenState extends State<CustomQuizScreen> {
  String _topic = 'Addition';
  String _difficulty = 'Medium';
  int _questionCount = 10;
  int _timeLimit = 60;
  bool _useKeypad = false;
  int? _customTableNumber;

  final TextEditingController _tableController = TextEditingController();

  @override
  void dispose() {
    _tableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Custom Quiz Creator 🚀'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium 3D Header Card
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 24.r,
                  padding: EdgeInsets.all(16.r),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.r),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.tune_rounded, color: Colors.white, size: 26.r),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Build Your Own Custom Quiz',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.sp),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Customize topic, difficulty, time & question count',
                              style: TextStyle(color: Colors.white70, fontSize: 11.sp, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // 1. SELECT TOPIC
                Row(
                  children: [
                    Icon(Icons.category_rounded, size: 18.r, color: const Color(0xFF2563EB)),
                    SizedBox(width: 6.w),
                    Text('1. Select Math Topic', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5.sp, color: textThemeColor)),
                  ],
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      dropdownColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                      value: _topic,
                      items: [
                        'Addition',
                        'Subtraction',
                        'Multiplication',
                        'Division',
                        'Percentage',
                        'Squares',
                        'Square Roots',
                        'Missing Number',
                        'True/False',
                        'Specific Table'
                      ].map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.sp, color: textThemeColor)),
                      )).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _topic = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
                if (_topic == 'Specific Table') ...[
                  SizedBox(height: 12.h),
                  TextField(
                    controller: _tableController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp, color: textThemeColor),
                    decoration: InputDecoration(
                      hintText: 'Enter Table Number (e.g. 7, 13, 24)',
                      filled: true,
                      fillColor: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                    ),
                    onChanged: (val) {
                      final parsed = int.tryParse(val.trim());
                      setState(() {
                        _customTableNumber = parsed;
                      });
                    },
                  ),
                ],
                SizedBox(height: 20.h),

                // 2. DIFFICULTY
                Row(
                  children: [
                    Icon(Icons.speed_rounded, size: 18.r, color: const Color(0xFF10B981)),
                    SizedBox(width: 6.w),
                    Text('2. Difficulty Level', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5.sp, color: textThemeColor)),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: ['Easy', 'Medium', 'Hard'].map((diff) {
                    final isSel = _difficulty == diff;
                    Color btnColor = const Color(0xFF10B981);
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
                              color: isSel ? btnColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: isSel ? btnColor : Colors.transparent, width: 1.5.w),
                              boxShadow: isSel
                                  ? [BoxShadow(color: btnColor.withOpacity(0.4), blurRadius: 8.r, offset: Offset(0, 3.h))]
                                  : [],
                            ),
                            child: Text(
                              diff,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w900,
                                color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 20.h),

                // 3. QUESTION COUNT
                Row(
                  children: [
                    Icon(Icons.quiz_rounded, size: 18.r, color: const Color(0xFF8B5CF6)),
                    SizedBox(width: 6.w),
                    Text('3. Question Count', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5.sp, color: textThemeColor)),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [5, 10, 15, 20, 30].map((cnt) {
                    final isSel = _questionCount == cnt;
                    const pillColor = Color(0xFF8B5CF6);

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: GestureDetector(
                          onTap: () => setState(() => _questionCount = cnt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                              color: isSel ? pillColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: isSel ? pillColor : Colors.transparent, width: 1.5.w),
                              boxShadow: isSel
                                  ? [BoxShadow(color: pillColor.withOpacity(0.4), blurRadius: 8.r, offset: Offset(0, 3.h))]
                                  : [],
                            ),
                            child: Text(
                              '$cnt',
                              textAlign: TextAlign.center,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w900,
                                color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 20.h),

                // 4. TIME LIMIT
                Row(
                  children: [
                    Icon(Icons.timer_rounded, size: 18.r, color: const Color(0xFFF59E0B)),
                    SizedBox(width: 6.w),
                    Text('4. Time Limit', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5.sp, color: textThemeColor)),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [30, 60, 90, 120].map((sec) {
                    final isSel = _timeLimit == sec;
                    const timerColor = Color(0xFFF59E0B);

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: GestureDetector(
                          onTap: () => setState(() => _timeLimit = sec),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                              color: isSel ? timerColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: isSel ? timerColor : Colors.transparent, width: 1.5.w),
                              boxShadow: isSel
                                  ? [BoxShadow(color: timerColor.withOpacity(0.4), blurRadius: 8.r, offset: Offset(0, 3.h))]
                                  : [],
                            ),
                            child: Text(
                              '${sec}s',
                              textAlign: TextAlign.center,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w900,
                                color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 20.h),

                // 5. INPUT MODE
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFF2563EB),
                    title: Text(
                      'Use Custom Numeric Keypad',
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: textThemeColor),
                    ),
                    subtitle: Text(
                      'Default is 4 Multiple Choice options',
                      style: TextStyle(fontSize: 10.5.sp, color: isDark ? Colors.white60 : AppColors.secondaryText),
                    ),
                    value: _useKeypad,
                    onChanged: (val) => setState(() => _useKeypad = val),
                  ),
                ),
                SizedBox(height: 24.h),

                // 3D START BUTTON
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 20.r,
                  height: 52.h,
                  onTap: () {
                    context.push('/gameplay', extra: {
                      'topic': _topic == 'Specific Table' ? 'Multiplication Tables (1–20)' : _topic,
                      'tableNumber': _topic == 'Specific Table' ? _customTableNumber : null,
                      'difficulty': _difficulty,
                      'questionCount': _questionCount,
                      'timeLimit': _timeLimit,
                      'useKeypad': _useKeypad,
                      'mode': 'custom',
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 24.r),
                      SizedBox(width: 8.w),
                      Text(
                        'START CUSTOM QUIZ 🚀',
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
                SizedBox(height: 30.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
