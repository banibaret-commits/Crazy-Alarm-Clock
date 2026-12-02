import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crazy_alarm_clock/models/alarm.dart';
import 'package:crazy_alarm_clock/models/math_question.dart';
import 'package:crazy_alarm_clock/screens/math_challenge_screen.dart';
import 'package:crazy_alarm_clock/services/alarm_sound.dart';

void main() {
  group('Crazy Alarm Clock Automated Tests', () {

    // Test 1: Verifies MathQuestion correctness logic
    test('Test 1: MathQuestion validates correct and incorrect answers', () {
      const question = MathQuestion(5, 6);

      // Equation format check
      expect(question.equation, equals('5 × 6 = ?'));

      // Expected product check
      expect(question.answer, equals(30));

      // Input validation check
      expect(question.isCorrect('30'), isTrue);
      expect(question.isCorrect('  30  '), isTrue); // handles trimming
      expect(question.isCorrect('25'), isFalse);
      expect(question.isCorrect('abc'), isFalse);
    });

    // Test 2: Verifies Alarm model serialization (toMap and fromMap for SQLite)
    test('Test 2: Alarm model serializes correctly to and from Map', () {
      final alarm = Alarm(
        id: 1,
        hour: 7,
        minute: 30,
        days: [true, true, false, false, false, false, false],
        enabled: true,
        song: 'alarm.m4a',
        mathCount: 3,
      );

      final map = alarm.toMap();

      expect(map['hour'], equals(7));
      expect(map['minute'], equals(30));
      expect(map['days'], equals('1,1,0,0,0,0,0'));
      expect(map['enabled'], equals(1));
      expect(map['song'], equals('alarm.m4a'));
      expect(map['math_count'], equals(3));

      final reconstructed = Alarm.fromMap(map);

      expect(reconstructed.id, equals(1));
      expect(reconstructed.hour, equals(7));
      expect(reconstructed.minute, equals(30));
      expect(reconstructed.days, equals([true, true, false, false, false, false, false]));
      expect(reconstructed.enabled, isTrue);
      expect(reconstructed.song, equals('alarm.m4a'));
      expect(reconstructed.mathCount, equals(3));
    });

    // Test 3: Widget test verifying MathChallengeScreen renders and handles input
    testWidgets('Test 3: MathChallengeScreen renders question and processes input', (WidgetTester tester) async {
      // Create a fixed test question (2 x 3 = 6)
      const fixedQuestion = MathQuestion(2, 3);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MathChallengeScreen(question: fixedQuestion),
          ),
        ),
      );

      // Verify equation text is displayed
      expect(find.text('2 × 3 = ?'), findsOneWidget);
      expect(find.text('Question 1 of 3'), findsOneWidget);

      // Enter incorrect answer and test error feedback
      await tester.enterText(find.byKey(const Key('answer')), '10');
      await tester.tap(find.byKey(const Key('submit')));
      await tester.pump();

      expect(find.text('Incorrect! Try again.'), findsOneWidget);

      // Enter correct answer for question 1
      await tester.enterText(find.byKey(const Key('answer')), '6');
      await tester.tap(find.byKey(const Key('submit')));
      await tester.pump();

      // Should advance to question 2
      expect(find.text('Question 2 of 3'), findsOneWidget);
    });

  });
}