import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/alarm_screen.dart';
import 'services/alarm_scheduler.dart';

final GlobalKey<NavigatorState> navigatorKey =
GlobalKey<NavigatorState>();

String? pendingAlarmPayload;

void openAlarm(String? payload) {
  final alarmId = int.tryParse(payload ?? '');

  if (alarmId == null) return;

  final navigator = navigatorKey.currentState;

  if (navigator == null) {
    pendingAlarmPayload = payload;
    return;
  }

  navigator.push(
    MaterialPageRoute(
      builder: (_) => AlarmDemoScreen(alarmId: alarmId),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AlarmScheduler.instance.initialize(
    onNotificationTap: openAlarm,
  );

  final launchDetails = await AlarmScheduler.instance.notifications
      .getNotificationAppLaunchDetails();

  if (launchDetails?.didNotificationLaunchApp == true) {
    pendingAlarmPayload =
        launchDetails?.notificationResponse?.payload;
  }

  runApp(const MathAlarmApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    final payload = pendingAlarmPayload;
    pendingAlarmPayload = null;

    if (payload != null) {
      openAlarm(payload);
    }
  });
}

class MathAlarmApp extends StatelessWidget {
  const MathAlarmApp({
    super.key,
    this.questionFactory,
    this.alarmSound,
  });

  final dynamic questionFactory;
  final dynamic alarmSound;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Crazy Alarm Clock',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF355CAA),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}