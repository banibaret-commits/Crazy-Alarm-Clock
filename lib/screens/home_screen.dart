import 'package:flutter/material.dart';

import '../models/math_question.dart';
import '../services/alarm_sound.dart';
import 'alarm_screen.dart';
import 'progress_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.questionFactory, this.alarmSound});

  final MathQuestion Function()? questionFactory;
  final AlarmSound? alarmSound;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crazy Alarm Clock'),
        actions: [
          IconButton(
            tooltip: 'My progress',
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProgressScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.alarm, size: 80),
                const SizedBox(height: 24),
                const Text('Crazy Alarm Clock',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text(
                  'Test the ringing alarm and its math challenge.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Simulate alarm'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AlarmDemoScreen(
                          questionFactory: questionFactory,
                          alarmSound: alarmSound,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
