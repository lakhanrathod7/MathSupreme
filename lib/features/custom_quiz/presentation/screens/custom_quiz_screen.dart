import 'package:flutter/material.dart';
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
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium 3D Header Card
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 24,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.tune_rounded, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Build Your Own Custom Quiz',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Customize topic, difficulty, time & question count',
                              style: TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 1. SELECT TOPIC
                Row(
                  children: [
                    const Icon(Icons.category_rounded, size: 18, color: Color(0xFF2563EB)),
                    const SizedBox(width: 6),
                    Text('1. Select Math Topic', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: textThemeColor)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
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
                        child: Text(t, style: TextStyle(fontWeight: FontWeight.w800, color: textThemeColor)),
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
                  const SizedBox(height: 12),
                  TextField(
                    controller: _tableController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontWeight: FontWeight.bold, color: textThemeColor),
                    decoration: InputDecoration(
                      hintText: 'Enter Table Number (e.g. 7, 13, 24)',
                      filled: true,
                      fillColor: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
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
                const SizedBox(height: 22),

                // 2. DIFFICULTY
                Row(
                  children: [
                    const Icon(Icons.speed_rounded, size: 18, color: Color(0xFF10B981)),
                    const SizedBox(width: 6),
                    Text('2. Difficulty Level', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: textThemeColor)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['Easy', 'Medium', 'Hard'].map((diff) {
                    final isSel = _difficulty == diff;
                    Color btnColor = const Color(0xFF10B981);
                    if (diff == 'Medium') btnColor = const Color(0xFF3B82F6);
                    if (diff == 'Hard') btnColor = const Color(0xFFEF4444);

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: GestureDetector(
                          onTap: () => setState(() => _difficulty = diff),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSel ? btnColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isSel ? btnColor : Colors.transparent, width: 1.5),
                              boxShadow: isSel
                                  ? [BoxShadow(color: btnColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))]
                                  : [],
                            ),
                            child: Text(
                              diff,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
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
                const SizedBox(height: 22),

                // 3. QUESTION COUNT
                Row(
                  children: [
                    const Icon(Icons.quiz_rounded, size: 18, color: Color(0xFF8B5CF6)),
                    const SizedBox(width: 6),
                    Text('3. Question Count', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: textThemeColor)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [5, 10, 15, 20, 30].map((cnt) {
                    final isSel = _questionCount == cnt;
                    const pillColor = Color(0xFF8B5CF6);

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: GestureDetector(
                          onTap: () => setState(() => _questionCount = cnt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSel ? pillColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isSel ? pillColor : Colors.transparent, width: 1.5),
                              boxShadow: isSel
                                  ? [BoxShadow(color: pillColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))]
                                  : [],
                            ),
                            child: Text(
                              '$cnt',
                              textAlign: TextAlign.center,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 13.5,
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
                const SizedBox(height: 22),

                // 4. TIME LIMIT
                Row(
                  children: [
                    const Icon(Icons.timer_rounded, size: 18, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 6),
                    Text('4. Time Limit', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: textThemeColor)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [30, 60, 90, 120].map((sec) {
                    final isSel = _timeLimit == sec;
                    const timerColor = Color(0xFFF59E0B);

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: GestureDetector(
                          onTap: () => setState(() => _timeLimit = sec),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSel ? timerColor : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isSel ? timerColor : Colors.transparent, width: 1.5),
                              boxShadow: isSel
                                  ? [BoxShadow(color: timerColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))]
                                  : [],
                            ),
                            child: Text(
                              '${sec}s',
                              textAlign: TextAlign.center,
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 13.5,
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
                const SizedBox(height: 20),

                // 5. INPUT MODE
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFF2563EB),
                    title: Text(
                      'Use Custom Numeric Keypad',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textThemeColor),
                    ),
                    subtitle: Text(
                      'Default is 4 Multiple Choice options',
                      style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : AppColors.secondaryText),
                    ),
                    value: _useKeypad,
                    onChanged: (val) => setState(() => _useKeypad = val),
                  ),
                ),
                const SizedBox(height: 28),

                // 3D START BUTTON
                Neumorphic3DCard(
                  gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  borderRadius: 20,
                  height: 54,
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
                    children: const [
                      Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'START CUSTOM QUIZ 🚀',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
