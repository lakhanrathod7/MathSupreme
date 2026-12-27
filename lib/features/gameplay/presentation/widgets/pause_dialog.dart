import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';

class PauseDialog extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onQuit;

  const PauseDialog({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final textThemeColor = isDark ? Colors.white : AppColors.darkNavy;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: dialogBg,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 3D Pause Icon Badge
            const Neumorphic3DCard(
              gradientColors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
              borderRadius: 24,
              height: 64,
              width: 64,
              child: Icon(Icons.pause_rounded, size: 36, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'Game Paused',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: textThemeColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Take a breath! What would you like to do?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Colors.white70 : AppColors.secondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // 3D Resume Button
            Neumorphic3DCard(
              gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
              borderRadius: 18,
              height: 50,
              onTap: () {
                Navigator.pop(context);
                onResume();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'RESUME GAME',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3D Restart Button
            Neumorphic3DCard(
              gradientColors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
              borderRadius: 18,
              height: 50,
              onTap: () {
                Navigator.pop(context);
                onRestart();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'RESTART LEVEL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Quit Button
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                onQuit();
              },
              icon: const Icon(Icons.exit_to_app_rounded, color: AppColors.errorRed, size: 20),
              label: const Text(
                'Quit Match',
                style: TextStyle(
                  color: AppColors.errorRed,
                  fontWeight: FontWeight.w900,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
