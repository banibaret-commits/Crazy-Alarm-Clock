import 'package:flutter/material.dart';

import 'models/math_question.dart';
import 'screens/home_screen.dart';
import 'services/alarm_sound.dart';

void main() => runApp(const MathAlarmApp());

class MathAlarmApp extends StatelessWidget {
  const MathAlarmApp({super.key, this.questionFactory, this.alarmSound});

  // Optional factory lets widget tests supply a known equation.
  final MathQuestion Function()? questionFactory;
  final AlarmSound? alarmSound;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Crazy Alarm Clock',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff355caa),
        ),
        useMaterial3: true,
      ),
      home: HomeScreen(
        questionFactory: questionFactory,
        alarmSound: alarmSound,
      ),
    );
  }
}
