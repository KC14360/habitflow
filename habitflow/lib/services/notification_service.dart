import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return; // Notifications not supported on web

    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      );

      await _localNotifications.initialize(
        settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Notifications not available: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb || !_initialized) return false;
    try {
      // Use a simple try-catch approach instead of Platform checks
      try {
        final iosPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        if (iosPlugin != null) {
          final result = await iosPlugin.requestPermissions(alert: true, badge: true, sound: true);
          return result ?? false;
        }
      } catch (_) {}
      try {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          final result = await androidPlugin.requestNotificationsPermission();
          return result ?? false;
        }
      } catch (_) {}
    } catch (e) {
      debugPrint('Request permissions error: $e');
    }
    return false;
  }

  Future<void> scheduleHabitReminder({
    required int notificationId,
    required String habitTitle,
    required TimeOfDay time,
    required List<int>? specificDays,
  }) async {
    if (kIsWeb || !_initialized) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        'habit_reminders', 'Habit Reminders',
        channelDescription: 'Reminders for your daily habits',
        importance: Importance.high, priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      const iosDetails = DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true);
      const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

      await _localNotifications.periodicallyShow(
        id: notificationId,
        title: 'Time for: $habitTitle',
        body: 'Don\'t break your streak! Tap to mark it done.',
        repeatInterval: RepeatInterval.daily,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Schedule reminder error: $e');
    }
  }

  Future<void> cancelHabitReminder(int notificationId) async {
    if (kIsWeb || !_initialized) return;
    try {
      await _localNotifications.cancel(id: notificationId);
      for (int i = 0; i < 7; i++) {
        await _localNotifications.cancel(id: notificationId + i);
      }
    } catch (e) {
      debugPrint('Cancel reminder error: $e');
    }
  }

  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb || !_initialized) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        'general', 'General Notifications',
        channelDescription: 'General app notifications',
        importance: Importance.high, priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      const iosDetails = DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true);
      const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
      await _localNotifications.show(id: id, title: title, body: body, notificationDetails: details, payload: payload);
    } catch (e) {
      debugPrint('Show notification error: $e');
    }
  }

  Future<void> showReEngagementNotification(int missedDays) async {
    String body;
    if (missedDays == 1) {
      body = 'You missed yesterday. Get back on track today! 💪';
    } else if (missedDays == 2) {
      body = 'You\'ve missed 2 days. Your streaks are at risk! 🔥';
    } else {
      body = 'It\'s been $missedDays days. Your habits miss you! 🌟';
    }
    await showInstantNotification(id: 9999, title: 'HabitFlow Misses You!', body: body);
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _localNotifications.cancelAll();
    } catch (e) {
      debugPrint('Cancel all error: $e');
    }
  }
}
