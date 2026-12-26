import 'package:flutter/material.dart';

class Illustration3D extends StatelessWidget {
  final String type;
  final double size;

  const Illustration3D({
    super.key,
    required this.type,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    String filename = type;
    if (type == 'hearts_3d') filename = 'heart_3d';

    final assetPath = 'assets/images/$filename.png';

    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: size,
          height: size,
          child: Icon(
            _getFallbackIcon(type),
            color: Colors.white,
            size: size * 0.6,
          ),
        );
      },
    );
  }

  IconData _getFallbackIcon(String type) {
    switch (type) {
      case 'icon_plus_3d':
        return Icons.add_rounded;
      case 'icon_minus_3d':
        return Icons.remove_rounded;
      case 'icon_multiply_3d':
        return Icons.close_rounded;
      case 'icon_divide_3d':
        return Icons.percent_rounded;
      case 'trophy_3d':
        return Icons.emoji_events_rounded;
      case 'swords_3d':
        return Icons.sports_esports_rounded;
      case 'heart_3d':
      case 'hearts_3d':
        return Icons.favorite_rounded;
      case 'target_3d':
        return Icons.tune_rounded;
      case 'zen_3d':
        return Icons.spa_rounded;
      case 'pie_chart_3d':
        return Icons.pie_chart_rounded;
      case 'question_box_3d':
        return Icons.help_outline_rounded;
      case 'balance_scale_3d':
        return Icons.scale_rounded;
      case 'math_puzzle_3d':
        return Icons.extension_rounded;
      case 'stopwatch_3d':
        return Icons.timer_rounded;
      case 'dice_3d':
        return Icons.casino_rounded;
      default:
        return Icons.extension_rounded;
    }
  }
}
