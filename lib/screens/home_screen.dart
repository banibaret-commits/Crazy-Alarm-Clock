import 'package:flutter/material.dart';

import '../models/alarm.dart';
import '../services/alarm_database.dart';
import '../services/alarm_scheduler.dart';
import 'alarm_screen.dart';
import 'alarm_setup_screen.dart';
import 'progress_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color teamBlue = Color(0xFF355CAA);

  List<Alarm> alarms = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAlarms();
  }

  Future<void> loadAlarms() async {
    try {
      final savedAlarms = await AlarmDatabase.instance.getAlarms();

      if (!mounted) return;

      setState(() {
        alarms = savedAlarms;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not load alarms: $error')));
    }
  }

  Future<void> addAlarm() async {
    final Alarm? newAlarm = await Navigator.push<Alarm>(
      context,
      MaterialPageRoute(builder: (_) => const AlarmSetupScreen()),
    );

    if (newAlarm == null) return;

    try {
      final id = await AlarmDatabase.instance.insertAlarm(newAlarm);
      final savedAlarm = Alarm(
        id: id,
        hour: newAlarm.hour,
        minute: newAlarm.minute,
        days: newAlarm.days,
        enabled: newAlarm.enabled,
        song: newAlarm.song,
        mathCount: newAlarm.mathCount,
      );

      await AlarmScheduler.instance.scheduleAlarm(savedAlarm);
      await loadAlarms(); // This refreshes the home screen list immediately
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save alarm: $error')));
    }
  }

  Future<void> toggleAlarm(Alarm alarm, bool enabled) async {
    if (alarm.id == null) return;

    final updatedAlarm = alarm.copyWith(enabled: enabled);

    try {
      await AlarmDatabase.instance.updateAlarm(updatedAlarm);

      if (enabled) {
        await AlarmScheduler.instance.scheduleAlarm(updatedAlarm);
      } else {
        await AlarmScheduler.instance.cancelAlarm(alarm.id!);
      }

      await loadAlarms();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update alarm: $error')));
    }
  }

  Future<void> deleteAlarm(Alarm alarm) async {
    if (alarm.id == null) return;

    try {
      await AlarmScheduler.instance.cancelAlarm(alarm.id!);
      await AlarmDatabase.instance.deleteAlarm(alarm.id!);
      await loadAlarms();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete alarm: $error')));
    }
  }

  String formatDays(List<bool> days) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final selected = <String>[];

    for (int i = 0; i < days.length && i < names.length; i++) {
      if (days[i]) selected.add(names[i]);
    }

    return selected.isEmpty ? 'No days selected' : selected.join(', ');
  }

  String formatTime(Alarm alarm) {
    return TimeOfDay(hour: alarm.hour, minute: alarm.minute).format(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crazy Alarm Clock (Math)'),
        backgroundColor: teamBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'My progress',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProgressScreen(
                  alarmCountLoader: () async =>
                      (await AlarmDatabase.instance.getAlarms()).length,
                ),
              ),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : alarms.isEmpty
              ? const Center(
                  child: Text(
                    'No alarms yet.\nTap + to create your first alarm.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: alarms.length,
                  itemBuilder: (context, index) {
                    final alarm = alarms[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text(
                          formatTime(alarm),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Days: ${formatDays(alarm.days)}'),
                            Text(
                              'Song: ${alarm.song} | Math Problems: ${alarm.mathCount}',
                            ),
                          ],
                        ),
                        isThreeLine: true,
                        leading:
                            const Icon(Icons.alarm, color: teamBlue, size: 32),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: alarm.enabled,
                              activeColor: teamBlue,
                              onChanged: (value) {
                                toggleAlarm(alarm, value);
                              },
                            ),
                            IconButton(
                              tooltip: 'Delete alarm',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => deleteAlarm(alarm),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: addAlarm,
        backgroundColor: teamBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: OutlinedButton.icon(
          onPressed: () async {
            // Fetch alarms from database to pass a valid ID for testing
            final savedAlarms = await AlarmDatabase.instance.getAlarms();
            if (!mounted) return;

            final testAlarmId =
                savedAlarms.isNotEmpty ? savedAlarms.first.id : null;

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AlarmDemoScreen(alarmId: testAlarmId),
              ),
            );
          },
          icon: const Icon(Icons.play_arrow),
          label: const Text('Simulate alarm'),
        ),
      ),
    );
  }
}
