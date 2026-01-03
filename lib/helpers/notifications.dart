import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:focus_flow/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

Future<void> scheduleNotification(
    int id,
    String title,
    String body,
    Duration delay,
) async {
  final plugin = NotificationService().plugin;

  await plugin.zonedSchedule(
    id,
    title,
    body,
    tz.TZDateTime.now(tz.local).add(delay),
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'focus_channel',
        'Focus Reminders',
        channelDescription: 'Session reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    payload: 'focus_reminder',
  );
}
