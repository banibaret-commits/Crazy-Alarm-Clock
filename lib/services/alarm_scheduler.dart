
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/alarm.dart';

class AlarmScheduler {
  AlarmScheduler._();

  static final instance = AlarmScheduler._();

  final FlutterLocalNotificationsPlugin notifications =
  FlutterLocalNotificationsPlugin();

  Future<void> initialize({
    required void Function(String? payload) onNotificationTap,
  }) async {
    tz_data.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        onNotificationTap(response.payload);
      },
    );

    final androidPlugin = notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
    await androidPlugin?.requestFullScreenIntentPermission();
  }

  Future<void> scheduleAlarm(Alarm alarm) async {
    if (alarm.id == null) return;

    await cancelAlarm(alarm.id!);

    if (!alarm.enabled) return;

    final soundName = alarm.song.split('.').first;
    final channelId = 'crazy_alarm_$soundName';

    for (int day = 0; day < alarm.days.length; day++) {
      if (!alarm.days[day]) continue;

      final now = tz.TZDateTime.now(tz.local);

      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        alarm.hour,
        alarm.minute,
      );

      while (scheduledDate.weekday != day + 1 ||
          !scheduledDate.isAfter(now)) {
        scheduledDate = scheduledDate.add(
          const Duration(days: 1),
        );
      }

      await notifications.zonedSchedule(
        id: alarm.id! * 10 + day + 1,
        title: 'Crazy Alarm!',
        body: 'Time to wake up. Solve the math challenge!',
        scheduledDate: scheduledDate,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            'Crazy Alarm - $soundName',
            channelDescription: 'Crazy Alarm Clock notifications',
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            visibility: NotificationVisibility.public,
            fullScreenIntent: true,
            ongoing: true,
            autoCancel: false,
            playSound: true,
            sound: RawResourceAndroidNotificationSound(soundName),
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: alarm.id.toString(),
      );
    }
  }

  Future<void> cancelAlarm(int alarmId) async {
    for (int day = 0; day < 7; day++) {
      await notifications.cancel(
        id: alarmId * 10 + day + 1,
      );
    }
  }
}
