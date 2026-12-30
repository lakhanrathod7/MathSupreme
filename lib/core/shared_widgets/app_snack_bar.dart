
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum SnackBarType { info, success, warning, error }

class AppSnackBar {
  static void show(
      BuildContext context, {
        required String message,
        IconData? icon,
        SnackBarType type = SnackBarType.info,
        Duration duration = const Duration(seconds: 2),
      }) {
    late final List<Color> gradientColors;
    late final IconData defaultIcon;

    switch (type) {
      case SnackBarType.success:
        gradientColors = const [
          Color(0xFF059669),
          Color(0xFF10B981),
        ];
        defaultIcon = Icons.check_circle_rounded;
        break;

      case SnackBarType.warning:
        gradientColors = const [
          Color(0xFFF59E0B),
          Color(0xFFD97706),
        ];
        defaultIcon = Icons.warning_amber_rounded;
        break;

      case SnackBarType.error:
        gradientColors = const [
          Color(0xFFEF4444),
          Color(0xFFDC2626),
        ];
        defaultIcon = Icons.cancel_rounded;
        break;

      case SnackBarType.info:
        gradientColors = const [
          Color(0xFF2563EB),
          Color(0xFF1D4ED8),
        ];
        defaultIcon = Icons.info_outline_rounded;
        break;
    }

    final finalIcon = icon ?? defaultIcon;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 12.h,
        ),
        clipBehavior: Clip.none,

        content: Material(
          color: Colors.transparent,
          elevation: 0,
          shadowColor: Colors.black.withOpacity(0.18),
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: Colors.white.withOpacity(0.25),
                width: 1.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.18),
                  blurRadius: 14.r,
                  spreadRadius: 0,
                  offset: Offset(0, 5.h),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18.r),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
                child: Row(
                  children: [
                    // Icon container
                    Container(
                      padding: EdgeInsets.all(7.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        finalIcon,
                        color: Colors.white,
                        size: 20.r,
                      ),
                    ),

                    SizedBox(width: 12.w),

                    // Message
                    Expanded(
                      child: Text(
                        message,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.2,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
