
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crazy_alarm_clock/models/alarm.dart';
import 'package:crazy_alarm_clock/screens/alarm_setup_screen.dart';

void main() {
  group('Alarm Setup Tests', () {
    testWidgets('Cannot save an alarm without selecting a day',
            (tester) async {
          Alarm? savedAlarm;

          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () async {
                      savedAlarm = await Navigator.push<Alarm>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AlarmSetupScreen(),
                        ),
                      );
                    },
                    child: const Text('Open setup'),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open setup'));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Save Alarm'));
          await tester.pump();

          expect(
            find.text('Please select at least one day.'),
            findsOneWidget,
          );
          expect(savedAlarm, isNull);
          expect(find.text('Set Alarm'), findsOneWidget);
        });

    testWidgets('Can configure and save an alarm', (tester) async {
      Alarm? savedAlarm;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  savedAlarm = await Navigator.push<Alarm>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AlarmSetupScreen(),
                    ),
                  );
                },
                child: const Text('Open setup'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open setup'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mon'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('rooster.wav').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Alarm'));
      await tester.pumpAndSettle();

      expect(savedAlarm, isNotNull);
      expect(savedAlarm!.days.length, 7);
      expect(savedAlarm!.days[0], isTrue);
      expect(savedAlarm!.song, 'rooster.wav');
      expect(savedAlarm!.enabled, isTrue);
      expect(savedAlarm!.mathCount, 3);
      expect(savedAlarm!.hour, inInclusiveRange(0, 23));
      expect(savedAlarm!.minute, inInclusiveRange(0, 59));
    });
  });
}
