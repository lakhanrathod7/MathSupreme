import 'package:flutter/material.dart';

class WindingMapPainter extends CustomPainter {
  final List<Offset> nodePositions;
  final Color pathColor;

  WindingMapPainter({
    required this.nodePositions,
    required this.pathColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (nodePositions.length < 2) return;

    final paintShadow = Paint()
      ..color = pathColor.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final paintLine = Paint()
      ..color = pathColor.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(nodePositions[0].dx, nodePositions[0].dy);

    for (int i = 0; i < nodePositions.length - 1; i++) {
      final p0 = nodePositions[i];
      final p1 = nodePositions[i + 1];

      final controlPointY = (p0.dy + p1.dy) / 2;
      path.cubicTo(
        p0.dx,
        controlPointY,
        p1.dx,
        controlPointY,
        p1.dx,
        p1.dy,
      );
    }

    canvas.drawPath(path, paintShadow);
    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant WindingMapPainter oldDelegate) {
    return oldDelegate.nodePositions != nodePositions || oldDelegate.pathColor != pathColor;
  }
}
