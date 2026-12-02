import 'package:flutter/material.dart';

import 'models/math_question.dart';
import 'screens/home_screen.dart';
import 'screens/alarm_screen.dart';
import 'services/alarm_scheduler.dart';
import 'services/alarm_sound.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AlarmScheduler.instance.initialize(
    onNotificationTap: (payload) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => const AlarmDemoScreen(),
        ),
      );
    },
  );

  runApp(const MathAlarmApp());
}

class MathAlarmApp extends StatelessWidget {
  const MathAlarmApp({super.key, this.questionFactory, this.alarmSound});

  final MathQuestion Function()? questionFactory;
  final AlarmSound? alarmSound;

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