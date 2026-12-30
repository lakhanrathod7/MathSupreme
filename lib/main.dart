import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/local_storage/local_storage_service.dart';
import 'core/notifications/notification_service.dart';
import 'core/providers/user_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStorageService = await LocalStorageService.init();

  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.scheduleDailyReminder(hour: 10, minute: 0);

  runApp(
    ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
      child: const MathSupremeApp(),
    ),
  );
}

class MathSupremeApp extends ConsumerWidget {
  const MathSupremeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProvider);

    return MaterialApp.router(
      title: 'Math Supreme',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: userProfile.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: AppRouter.router,
      builder: (context, child) {
        final mediaQueryData = MediaQuery.of(context);
        final screenWidth = mediaQueryData.size.width;
        final realHeight = mediaQueryData.size.height;
        final isTabletOrFoldable = screenWidth > 600;

        final clampedTextScaler = mediaQueryData.textScaler.clamp(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.15,
        );

        const maxMobileWidth = 480.0;
        final targetWidth = isTabletOrFoldable ? maxMobileWidth : screenWidth;

        final overrideMediaQuery = mediaQueryData.copyWith(
          size: Size(targetWidth, realHeight),
          textScaler: clampedTextScaler,
        );

        Widget content = MediaQuery(
          data: overrideMediaQuery,
          child: Builder(
            builder: (context) {
              ScreenUtil.configure(
                data: overrideMediaQuery,
                designSize: const Size(375, 812),
                minTextAdapt: true,
                splitScreenMode: true,
              );
              return child!;
            },
          ),
        );

        if (isTabletOrFoldable) {
          return ColoredBox(
            color: userProfile.isDarkMode
                ? const Color(0xFF0F172A)
                : const Color(0xFFF8FAFC),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxMobileWidth),
                child: content,
              ),
            ),
          );
        }

        return content;
      },
    );
  }
}
