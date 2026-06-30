import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

void main() async {
  final plugin = FlutterLocalNotificationsPlugin();
  
  // Test compiling initialize
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
  
  // Test compiling zonedSchedule
  await plugin.zonedSchedule(
    id: 1,
    title: 'Test',
    body: 'Test Body',
    scheduledDate: tz.TZDateTime.now(tz.local),
    notificationDetails: const NotificationDetails(),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  );
}
