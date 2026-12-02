import 'package:flutter/material.dart';
import '../models/alarm.dart';

class AlarmSetupScreen extends StatefulWidget {
  const AlarmSetupScreen({super.key});

  @override
  State<AlarmSetupScreen> createState() => _AlarmSetupScreenState();
}

class _AlarmSetupScreenState extends State<AlarmSetupScreen> {
  TimeOfDay selectedTime = TimeOfDay.now();

  final List<bool> selectedDays = [
    false,
    false,
    false,
    false,
    false,
    false,
    false,
  ];

  final List<String> weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  String selectedSong = 'alarm.m4a';
  final List<String> availableSongs = [
    'alarm.m4a',
    'bell_ring.m4a',
    'digital_beep.m4a',
  ];

  double mathCount = 3.0; // Horizontal slider selector for math problems

  Future<void> chooseTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null && mounted) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  void saveAlarm() {
    if (!selectedDays.contains(true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one day.'),
        ),
      );
      return;
    }

    final alarm = Alarm(
      hour: selectedTime.hour,
      minute: selectedTime.minute,
      days: List<bool>.from(selectedDays),
      song: selectedSong,
      mathCount: mathCount.toInt(),
    );

    Navigator.pop(context, alarm);
  }

  @override
  Widget build(BuildContext context) {
    const Color teamBlue = Color(0xFF355CAA);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Alarm'),
        backgroundColor: teamBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            const Text(
              'Choose alarm time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: chooseTime,
              child: Text(
                selectedTime.format(context),
                style: const TextStyle(fontSize: 32),
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Repeat on',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(7, (index) {
                return FilterChip(
                  label: Text(weekdays[index]),
                  selected: selectedDays[index],
                  selectedColor: teamBlue.withValues(alpha: 0.2),
                  checkmarkColor: teamBlue,
                  onSelected: (selected) {
                    setState(() {
                      selectedDays[index] = selected;
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 25),
            const Text(
              'Alarm Song',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedSong,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              items: availableSongs.map((song) {
                return DropdownMenuItem(
                  value: song,
                  child: Text(song),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedSong = value;
                  });
                }
              },
            ),
            const SizedBox(height: 25),
            Text(
              'Math Problems to Solve: ${mathCount.toInt()}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            const Text(
              'Horizontal volume style selector',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Slider(
              value: mathCount,
              min: 1,
              max: 5,
              divisions: 4,
              activeColor: teamBlue,
              label: '${mathCount.toInt()} problems',
              onChanged: (value) {
                setState(() {
                  mathCount = value;
                });
              },
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveAlarm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: teamBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  'Save Alarm',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}