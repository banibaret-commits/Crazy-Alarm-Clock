import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crazy_alarm_clock/main.dart';
import 'package:crazy_alarm_clock/models/math_question.dart';
import 'package:crazy_alarm_clock/services/alarm_sound.dart';

class FakeAlarmSound implements AlarmSound {
  int starts = 0;
  int stops = 0;

  @override
  Future<void> start() async { starts++; }
  @override
  Future<void> stop() async { stops++; }
  @override
  Future<void> dispose() async {}
}

void main() {
  test('Question validates answers and rejects invalid input', () {
    const question = MathQuestion(7, 8);
    expect(question.answer, 56);
    expect(question.isCorrect('56'), isTrue);
    expect(question.isCorrect(' 56 '), isTrue);
    expect(question.isCorrect('55'), isFalse);
    expect(question.isCorrect(''), isFalse);
    expect(question.isCorrect('abc'), isFalse);
  });

  test('Random multiplication factors are between 2 and 12', () {
    for (var i = 0; i < 100; i++) {
      final question = MathQuestion.random();
      expect(question.first, inInclusiveRange(2, 12));
      expect(question.second, inInclusiveRange(2, 12));
      expect(question.answer, question.first * question.second);
    }
  });

  testWidgets('Alarm only stops after the challenge is solved', (tester) async {
    final sound = FakeAlarmSound();
    await tester.pumpWidget(
      MathAlarmApp(
        questionFactory: () => const MathQuestion(7, 8),
        alarmSound: sound,
      ),
    );
    expect(sound.starts, 0);
    expect(find.text('Simulate alarm'), findsOneWidget);
    await tester.tap(find.text('Simulate alarm'));
    await tester.pumpAndSettle();
    expect(sound.starts, 1);
    expect(sound.stops, 0);

    expect(find.text('Alarm ringing!'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Alarm ringing!'), findsOneWidget);
    expect(sound.stops, 0);
    expect(find.byKey(const Key('equation')), findsNothing);

    await tester.tap(find.text('Turn off alarm'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('equation')), findsOneWidget);

    // The challenge cannot be exited through Android Back.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('equation')), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(find.byType(CloseButton), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('submit')));
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter an answer first.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('answer')));
    await tester.enterText(find.byKey(const Key('answer')), '55');
    await tester.ensureVisible(find.byKey(const Key('submit')));
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect! Try again.'), findsOneWidget);
    expect(find.text('Alarm turned off'), findsNothing);
    expect(sound.stops, 0);

    await tester.ensureVisible(find.byKey(const Key('answer')));
    await tester.enterText(find.byKey(const Key('answer')), '56');
    await tester.ensureVisible(find.byKey(const Key('submit')));
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 3'), findsOneWidget);
    expect(sound.stops, 0);

    final seen = <String>{'7 × 8 = ?'};
    for (var questionIndex = 2; questionIndex <= 3; questionIndex++) {
      expect(find.text('Question $questionIndex of 3'), findsOneWidget);
      final equation = tester.widget<Text>(find.byKey(const Key('equation'))).data!;
      expect(seen.add(equation), isTrue);
      final terms = RegExp(r'(\d+) × (\d+)').firstMatch(equation)!;
      final answer = int.parse(terms.group(1)!) * int.parse(terms.group(2)!);

      await tester.ensureVisible(find.byKey(const Key('answer')));
      await tester.enterText(find.byKey(const Key('answer')), answer.toString());
      await tester.ensureVisible(find.byKey(const Key('submit')));
      await tester.tap(find.byKey(const Key('submit')));
      await tester.pumpAndSettle();

      if (questionIndex < 3) {
        expect(sound.stops, 0);
        expect(find.text('Alarm turned off'), findsNothing);
      }
    }
    expect(find.text('Alarm turned off'), findsOneWidget);
    expect(sound.stops, 1);

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    expect(find.text('Simulate alarm'), findsOneWidget);
    await tester.tap(find.text('Simulate alarm'));
    await tester.pumpAndSettle();
    expect(sound.starts, 2);
    expect(find.text('Alarm ringing!'), findsOneWidget);
  });
}
