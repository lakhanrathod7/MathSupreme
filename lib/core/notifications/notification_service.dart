import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static const List<Map<String, String>> _reminderMessages = [
    {
      'title': '⚡ Level Up Your Math!',
      'body': 'Keep your daily streak alive! 🧠 Practice mental math for just 2 minutes today.',
    },
    {
      'title': '🔥 Don\'t Break Your Streak!',
      'body': 'Your brain is ready! Conquer a new level or master a Vedic math trick now.',
    },
    {
      'title': '🚀 Math Supreme Daily Challenge',
      'body': 'Ready for a quick 2-Player Duel or Mental Math speed run? Tap to play!',
    },
    {
      'title': '💡 Sharpen Your Mental Speed',
      'body': 'Solve 10 quick equations today and unlock your next competitive rank!',
    },
  ];

  Future<void> init() async {
    try {
      tz.initializeTimeZones();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _notificationsPlugin.initialize(initSettings);

      final androidImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
      }
    } catch (_) {}
  }

  Future<void> showInstantDemoNotification() async {
    try {
      final randomMsg = _reminderMessages[Random().nextInt(_reminderMessages.length)];

      const androidDetails = AndroidNotificationDetails(
        'math_daily_reminders',
        'Math Supreme Daily Reminders',
        channelDescription: 'Daily notifications to keep your streak alive & practice mental math',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(''),
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      await _notificationsPlugin.show(
        9999,
        randomMsg['title'],
        randomMsg['body'],
        notificationDetails,
      );
    } catch (_) {}
  }

  Future<void> scheduleDailyReminder({int hour = 10, int minute = 0}) async {
    try {
      await cancelDailyReminder();

      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);
      final randomMsg = _reminderMessages[Random().nextInt(_reminderMessages.length)];

      const androidDetails = AndroidNotificationDetails(
        'math_daily_reminders',
        'Math Supreme Daily Reminders',
        channelDescription: 'Daily notifications to keep your streak alive & practice mental math',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(''),
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      await _notificationsPlugin.zonedSchedule(
        1001,
        randomMsg['title'],
        randomMsg['body'],
        tzScheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  Future<void> cancelDailyReminder() async {
    try {
      await _notificationsPlugin.cancel(1001);
    } catch (_) {}
  }
}
