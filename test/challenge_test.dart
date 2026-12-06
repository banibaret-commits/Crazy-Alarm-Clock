import 'package:flutter_test/flutter_test.dart';
import 'package:crazy_alarm_clock/models/math_question.dart';

void main() {
  group('Math Challenge Tests', () {
    test('Question validates correct and incorrect answers', () {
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
  });
}
