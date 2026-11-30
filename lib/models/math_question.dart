import 'dart:math';

class MathQuestion {
  final int first;
  final int second;

  const MathQuestion(this.first, this.second);

  String get equation => '$first × $second = ?';

  int get answer => first * second;

  bool isCorrect(String input) => int.tryParse(input.trim()) == answer;

  factory MathQuestion.random() {
    final random = Random();
    return MathQuestion(random.nextInt(11) + 2, random.nextInt(11) + 2);
  }
}
