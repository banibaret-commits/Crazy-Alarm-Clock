import 'dart:async';

import 'package:flutter/material.dart';

import '../models/math_question.dart';
import '../services/alarm_sound.dart';
import 'math_challenge_screen.dart';

class AlarmDemoScreen extends StatefulWidget {
  const AlarmDemoScreen({super.key, this.questionFactory, this.alarmSound});

  final MathQuestion Function()? questionFactory;
  final AlarmSound? alarmSound;

  @override
  State<AlarmDemoScreen> createState() => _AlarmDemoScreenState();
}

class _AlarmDemoScreenState extends State<AlarmDemoScreen> {
  bool _isRinging = true;
  bool _challengeOpen = false;
  late final AlarmSound _sound;
  late Future<void> _soundStart;
  String? _audioError;

  @override
  void initState() {
    super.initState();
    _sound = widget.alarmSound ?? LoopingAlarmSound();
    _soundStart = _startAudio();
  }

  Future<void> _startAudio() async {
    try {
      await _sound.start();
    } catch (error) {
      debugPrint('Failed to play alarm audio: $error');
      if (mounted) {
        setState(() => _audioError = 'Could not play the alarm sound.');
      }
    }
  }

  @override
  void dispose() {
    // Wait for audio initialization before releasing its resources.
    unawaited(_soundStart.then((_) => _sound.dispose()).catchError((Object error) {
      debugPrint('Failed to release alarm audio: $error');
    }));
    super.dispose();
  }

  Future<void> _requestDismissal() async {
    if (!_isRinging || _challengeOpen) return;

    setState(() => _challengeOpen = true);
    final solved = await showMathChallenge(
      context,
      question: widget.questionFactory?.call(),
    );
    if (!mounted) return;

    // Keep the same audio player looping while the challenge is open.
    // Only a successful result from the challenge may stop it.
    if (solved) {
      try {
        await _soundStart;
        await _sound.stop();
      } catch (error) {
        debugPrint('Failed to stop alarm audio: $error');
        if (mounted) {
          setState(() {
            _challengeOpen = false;
            _audioError = 'Could not stop the audio. Please try again.';
          });
        }
        return;
      }
    }
    if (!mounted) return;

    setState(() {
      _challengeOpen = false;
      if (solved) {
        _isRinging = false;
        _audioError = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor =
        _isRinging ? theme.colorScheme.error : Colors.green.shade700;

    return PopScope(
      canPop: !_isRinging,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Alarm'),
          automaticallyImplyLeading: false,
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
                    Icon(
                      _isRinging ? Icons.alarm_on : Icons.check_circle_outline,
                      size: 94,
                      color: statusColor,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _isRinging ? 'Alarm ringing!' : 'Alarm turned off',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isRinging
                          ? 'Press Turn off alarm to start the math challenge.'
                          : 'All three answers correct! You completed the challenge.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    FilledButton(
                      onPressed: _isRinging
                          ? (_challengeOpen ? null : _requestDismissal)
                          : () => Navigator.of(context).pop(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          _isRinging ? 'Turn off alarm' : 'Back to home',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_audioError != null)
                      Text(
                        _audioError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    const Text(
                      'Prototype: looping audio, no scheduled alarm.',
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
