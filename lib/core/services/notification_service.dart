import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:get/get.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/islamic_event.dart';

class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<NotificationService> init() async {
    tz.initializeTimeZones();
    // Default to Asia/Kolkata timezone since default location is Imphal, Manipur
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (_) {
      // Fallback
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification click if needed
      },
    );

    return this;
  }

  Future<void> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  Future<void> schedulePrayerAlarms(
    List<IslamicEvent> events,
    Map<String, int> alarmOffsets,
  ) async {
    // Cancel all previous scheduled alerts first to avoid duplication
    await _localNotifications.cancelAll();

    final prayers = ['Fajr', 'Zuhr', 'Asr', 'Maghrib', 'Isha'];

    int notificationId = 0;
    for (final event in events) {
      if (!prayers.contains(event.title)) continue;

      final key = event.title.toLowerCase();
      final offset = alarmOffsets[key] ?? 0;

      // -999 represents silent/disabled alarm
      if (offset == -999) continue;

      final scheduledTime = event.startTime.add(Duration(minutes: offset));
      if (scheduledTime.isBefore(DateTime.now())) continue;

      final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'prayer_alarms_channel',
            'Prayer Alarms',
            channelDescription: 'Notifications for obligatory prayer times',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        sound: 'adhan.caf',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      String body = '';
      if (offset == 0) {
        body = 'It is time for ${event.title} prayer.';
      } else if (offset < 0) {
        body = '${event.title} prayer begins in ${offset.abs()} minutes.';
      } else {
        body = '${event.title} prayer started $offset minutes ago.';
      }

      try {
        await _localNotifications.zonedSchedule(
          id: notificationId++,
          title: '🕌 ${event.title} Prayer',
          body: body,
          scheduledDate: tzScheduledTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e) {
        debugPrint('Error scheduling notification for ${event.title}: $e');
      }
    }
  }
}
