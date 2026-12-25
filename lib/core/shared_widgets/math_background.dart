import 'package:flutter/material.dart';

class MathBackground extends StatelessWidget {
  final Widget child;

  const MathBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbolColor = isDark
        ? Colors.white.withOpacity(0.12)
        : const Color(0xFF2563EB).withOpacity(0.12);

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _MathSymbolsPainter(color: symbolColor),
          ),
        ),
        child,
      ],
    );
  }
}

class _MathSymbolsPainter extends CustomPainter {
  final Color color;

  _MathSymbolsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const symbols = ['+', '−', '×', '÷', '%', '√', '=', '²'];
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    final positions = [
      const Offset(0.06, 0.04),
      const Offset(0.82, 0.07),
      const Offset(0.42, 0.13),
      const Offset(0.15, 0.22),
      const Offset(0.86, 0.29),
      const Offset(0.52, 0.38),
      const Offset(0.08, 0.48),
      const Offset(0.90, 0.58),
      const Offset(0.38, 0.66),
      const Offset(0.76, 0.74),
      const Offset(0.12, 0.83),
      const Offset(0.68, 0.90),
    ];

    for (int i = 0; i < positions.length; i++) {
      final pos = positions[i];
      final symbol = symbols[i % symbols.length];
      final fontSize = 32.0 + (i % 3) * 14;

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
        Offset(pos.dx * size.width, pos.dy * size.height),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MathSymbolsPainter oldDelegate) => oldDelegate.color != color;
}
