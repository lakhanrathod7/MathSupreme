import 'dart:math';
import 'package:flutter/material.dart';

class MathBackground extends StatefulWidget {
  final Widget child;

  const MathBackground({super.key, required this.child});

  @override
  State<MathBackground> createState() => _MathBackgroundState();
}

class _MathBackgroundState extends State<MathBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbolColor = isDark
        ? Colors.white.withOpacity(0.08)
        : const Color(0xFF2563EB).withOpacity(0.08);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _AnimatedMathSymbolsPainter(
                  color: symbolColor,
                  progress: _controller.value,
                ),
              ),
            ),
            widget.child,
          ],
        );
      },
    );
  }
}

class _AnimatedMathSymbolsPainter extends CustomPainter {
  final Color color;
  final double progress;

  _AnimatedMathSymbolsPainter({
    required this.color,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Symbols repeated multiple times across the screen
    const symbols = [
      '+', '×', '%', '√', '−', '÷', '=', '²',
      '×', '+', '÷', '√', '²', '%', '−', '=',
      '√', '%', '+', '×', '=', '÷', '−', '²'
    ];
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    final basePositions = [
      const Offset(0.05, 0.04),
      const Offset(0.85, 0.07),
      const Offset(0.45, 0.12),
      const Offset(0.15, 0.20),
      const Offset(0.88, 0.25),
      const Offset(0.55, 0.32),
      const Offset(0.08, 0.40),
      const Offset(0.92, 0.47),
      const Offset(0.35, 0.54),
      const Offset(0.78, 0.60),
      const Offset(0.12, 0.66),
      const Offset(0.65, 0.72),
      const Offset(0.22, 0.78),
      const Offset(0.85, 0.84),
      const Offset(0.45, 0.90),
      const Offset(0.08, 0.95),
      const Offset(0.90, 0.97),
      const Offset(0.30, 0.25),
      const Offset(0.70, 0.38),
      const Offset(0.20, 0.50),
    ];

    for (int i = 0; i < basePositions.length; i++) {
      final basePos = basePositions[i];
      final symbol = symbols[i % symbols.length];
      final fontSize = 24.0 + (i % 4) * 8;

      final offsetY = sin((progress * 2 * pi) + (i * 0.7)) * 12.0;
      final offsetX = cos((progress * 2 * pi) + (i * 0.4)) * 8.0;

      textPainter.text = TextSpan(
        text: symbol,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (basePos.dx * size.width) + offsetX,
          (basePos.dy * size.height) + offsetY,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedMathSymbolsPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.progress != progress;
  }
}
