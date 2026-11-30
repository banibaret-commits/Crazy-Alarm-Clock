import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/math_question.dart';

/// Returns true only after all three correct answers. Any other result is not success.
Future<bool> showMathChallenge(
  BuildContext context, {
  MathQuestion? question,
}) async {
  final solved = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      fullscreenDialog: true,
      builder: (_) => MathChallengeScreen(
        question: question ?? MathQuestion.random(),
      ),
    ),
  );
  return solved == true;
}

class MathChallengeScreen extends StatefulWidget {
  const MathChallengeScreen({super.key, required this.question});

  final MathQuestion question;

  @override
  State<MathChallengeScreen> createState() => _MathChallengeScreenState();
}

class _MathChallengeScreenState extends State<MathChallengeScreen> {
  final _answerController = TextEditingController();
  String? _error;
  static const _questionCount = 3;
  late final List<MathQuestion> _questions;
  int _currentIndex = 0;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _questions = [widget.question];

    // Generate two additional, distinct multiplication questions.
    while (_questions.length < _questionCount) {
      final next = MathQuestion.random();
      if (!_questions.any((q) =>
          (q.first == next.first && q.second == next.second) ||
          (q.first == next.second && q.second == next.first))) {
        _questions.add(next);
      }
    }
  }

  void _submitAnswer() {
    if (_solved) return;

    final input = _answerController.text.trim();

    if (!_questions[_currentIndex].isCorrect(input)) {
      setState(() {
        _error = input.isEmpty
            ? 'Enter an answer first.'
            : 'Incorrect! Try again.';
      });
      return;
    }

    if (_currentIndex < _questionCount - 1) {
      setState(() {
        _currentIndex++;
        _error = null;
        _answerController.clear();
      });
      return;
    }

    // All three questions are now solved.
    setState(() => _solved = true);
    // Allow the new PopScope value to take effect before closing the route.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop(true);
      }
    });
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope<bool>(
      canPop: _solved,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Math challenge'),
          automaticallyImplyLeading: false, // No Back or Close button.
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.lock_clock, size: 64,
                        color: theme.colorScheme.primary),
                    const SizedBox(height: 18),
                    Text(
                      'Wake up!',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'The alarm is still ringing. Solve all three equations to turn it off.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Question ${_currentIndex + 1} of $_questionCount',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _solved ? 1 : _currentIndex / _questionCount,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _questions[_currentIndex].equation,
                          key: const Key('equation'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      key: const Key('answer'),
                      controller: _answerController,
                      enabled: !_solved,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submitAnswer(),
                      decoration: InputDecoration(
                        labelText: 'Your answer',
                        border: const OutlineInputBorder(),
                        errorText: _error,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('submit'),
                      onPressed: _solved ? null : _submitAnswer,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text('Submit answer'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'The challenge cannot be dismissed with the Back button.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
