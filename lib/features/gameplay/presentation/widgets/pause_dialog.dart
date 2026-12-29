import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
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
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 3D Pause Icon Badge
            Neumorphic3DCard(
              gradientColors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
              borderRadius: 24.r,
              height: 64.r,
              width: 64.r,
              child: Icon(Icons.pause_rounded, size: 36.r, color: Colors.white),
            ),
            SizedBox(height: 16.h),
            Text(
              'Game Paused',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w900,
                color: textThemeColor,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Take a breath! What would you like to do?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: isDark ? Colors.white70 : AppColors.secondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 24.h),

            // 3D Resume Button
            Neumorphic3DCard(
              gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
              borderRadius: 18.r,
              height: 50.h,
              onTap: () {
                Navigator.pop(context);
                onResume();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24.r),
                  SizedBox(width: 8.w),
                  Text(
                    'RESUME GAME',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            // 3D Restart Button
            Neumorphic3DCard(
              gradientColors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
              borderRadius: 18.r,
              height: 50.h,
              onTap: () {
                Navigator.pop(context);
                onRestart();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.refresh_rounded, color: Colors.white, size: 22.r),
                  SizedBox(width: 8.w),
                  Text(
                    'RESTART LEVEL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),

            // Quit Button
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                onQuit();
              },
              icon: Icon(Icons.exit_to_app_rounded, color: AppColors.errorRed, size: 20.r),
              label: Text(
                'Quit Match',
                style: TextStyle(
                  color: AppColors.errorRed,
                  fontWeight: FontWeight.w900,
                  fontSize: 13.5.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
