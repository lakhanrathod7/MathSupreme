import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/math_background.dart';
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
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Custom Quiz Creator'),
      ),
      body: MathBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.tune_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Build Your Own Quiz',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Customize topic, difficulty, time & question count',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 1. SELECT TOPIC
                const Text('1. Select Math Topic', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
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
                        ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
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
                ),
                if (_topic == 'Specific Table') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _tableController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter Table Number (e.g. 7, 13, 24)',
                      filled: true,
                      fillColor: Theme.of(context).cardTheme.color,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onChanged: (val) {
                      final parsed = int.tryParse(val.trim());
                      setState(() {
                        _customTableNumber = parsed;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 20),

                // 2. DIFFICULTY
                const Text('2. Difficulty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: ['Easy', 'Medium', 'Hard'].map((diff) {
                    final isSel = _difficulty == diff;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChip(
                          selected: isSel,
                          label: Text(diff),
                          selectedColor: AppColors.primaryBlue,
                          labelStyle: TextStyle(color: isSel ? Colors.white : null),
                          onSelected: (_) => setState(() => _difficulty = diff),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 3. QUESTION COUNT
                const Text('3. Question Count', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [5, 10, 15, 20, 30].map((cnt) {
                    final isSel = _questionCount == cnt;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ChoiceChip(
                          selected: isSel,
                          label: Text('$cnt', style: AppTheme.numericTextStyle),
                          selectedColor: AppColors.primaryBlue,
                          labelStyle: TextStyle(color: isSel ? Colors.white : null),
                          onSelected: (_) => setState(() => _questionCount = cnt),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 4. TIME LIMIT
                const Text('4. Time Limit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [30, 60, 90, 120].map((sec) {
                    final isSel = _timeLimit == sec;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ChoiceChip(
                          selected: isSel,
                          label: Text('${sec}s', style: AppTheme.numericTextStyle),
                          selectedColor: AppColors.primaryBlue,
                          labelStyle: TextStyle(color: isSel ? Colors.white : null),
                          onSelected: (_) => setState(() => _timeLimit = sec),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 5. INPUT MODE
                Card(
                  child: SwitchListTile(
                    title: const Text('Use Numeric Keypad Input', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: const Text('Default is 4 Multiple Choice options', style: TextStyle(fontSize: 11)),
                    value: _useKeypad,
                    onChanged: (val) => setState(() => _useKeypad = val),
                  ),
                ),
                const SizedBox(height: 28),

                // START BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Start Custom Quiz 🚀', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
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
