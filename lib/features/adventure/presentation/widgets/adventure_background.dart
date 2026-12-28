import 'dart:math';
import 'package:flutter/material.dart';

class AdventureBackground extends StatefulWidget {
  final Widget child;

  const AdventureBackground({
    super.key,
    required this.child,
  });

  @override
  State<AdventureBackground> createState() => _AdventureBackgroundState();
}

class _AdventureBackgroundState extends State<AdventureBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _leftSymbolController;

  static const List<_LeftSymbolData> _leftSymbols = [
    _LeftSymbolData(symbol: '∑', offset: Offset(28, 45), size: 22, phase: 0.0),
    _LeftSymbolData(symbol: 'π', offset: Offset(75, 110), size: 20, phase: 1.0),
    _LeftSymbolData(symbol: 'f(x)', offset: Offset(30, 270), size: 16, phase: 2.0),
    _LeftSymbolData(symbol: '√', offset: Offset(85, 380), size: 22, phase: 3.0),
    _LeftSymbolData(symbol: '%', offset: Offset(35, 530), size: 18, phase: 4.0),
  ];

  @override
  void initState() {
    super.initState();
    // Left Margin Math Symbols Float Controller (4s duration)
    _leftSymbolController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _leftSymbolController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgImagePath = isDark
        ? 'assets/images/adventure_backgroun_dark.png'
        : 'assets/images/adventure_backgroun.webp';

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      child: Stack(
        children: [
          // 1. Theme Background Image
          Positioned.fill(
            child: Image.asset(
              bgImagePath,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC));
              },
            ),
          ),

          // 2. Evenly Distributed Left Margin Math Symbols
          AnimatedBuilder(
            animation: _leftSymbolController,
            builder: (context, child) {
              final progress = _leftSymbolController.value;
              return Stack(
                children: _leftSymbols.map((data) {
                  final floatY = sin(progress * pi * 2 + data.phase) * 5;
                  final opacity = (0.20 + sin(progress * pi + data.phase) * 0.12).clamp(0.1, 0.35);

                  return Positioned(
                    left: data.offset.dx,
                    top: data.offset.dy + floatY,
                    child: Text(
                      data.symbol,
                      style: TextStyle(
                        fontSize: data.size,
                        fontWeight: FontWeight.w900,
                        color: (isDark ? Colors.white : const Color(0xFF4F46E5)).withOpacity(opacity),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          // 3. Main Interactive View Canvas
          widget.child,
        ],
      ),
    );
  }
}

class _LeftSymbolData {
  final String symbol;
  final Offset offset;
  final double size;
  final double phase;

  const _LeftSymbolData({
    required this.symbol,
    required this.offset,
    required this.size,
    required this.phase,
  });
}
