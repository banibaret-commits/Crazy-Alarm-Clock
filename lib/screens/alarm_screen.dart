import 'dart:async';

import 'package:flutter/material.dart';

import '../models/math_question.dart';
import '../models/alarm.dart';
import '../services/alarm_sound.dart';
import '../services/alarm_database.dart';
import '../services/alarm_scheduler.dart';
import 'math_challenge_screen.dart';
import '../models/progress_models.dart';
import '../services/progress_service.dart';
import 'session_reward_dialog.dart';

class AlarmDemoScreen extends StatefulWidget {
  const AlarmDemoScreen({
    super.key,
    this.questionFactory,
    this.alarmSound,
    this.alarmId,
  });

  final MathQuestion Function()? questionFactory;
  final AlarmSound? alarmSound;
  final int? alarmId;

  @override
  State<AlarmDemoScreen> createState() => _AlarmDemoScreenState();
}

class _AlarmDemoScreenState extends State<AlarmDemoScreen> {
  bool _isRinging = true;
  bool _challengeOpen = false;

  AlarmSound? _sound;
  Future<void>? _soundStart;

  String? _audioError;
  int _mathCount = 3;

  @override
  void initState() {
    super.initState();
    _loadAlarmAndStartAudio();
  }

  Future<void> _loadAlarmAndStartAudio() async {
    try {
      Alarm? alarm;

      if (widget.alarmId != null) {
        alarm = await AlarmDatabase.instance.getAlarmById(
          widget.alarmId!,
        );
      }

      if (!mounted) return;

      if (alarm != null) {
        setState(() {
          _mathCount = alarm!.mathCount.clamp(1, 3);
        });
      }

      _sound = widget.alarmSound ??
          LoopingAlarmSound(
            song: alarm?.song ?? 'alarm.m4a',
          );

      _soundStart = _startAudio();
      await _soundStart;
    } catch (error) {
      debugPrint('Failed to initialize alarm: $error');

      if (mounted) {
        setState(() {
          _audioError = 'Could not start the alarm sound.';
        });
      }
    }
  }

  Future<void> _startAudio() async {
    try {
      await _sound?.start();
    } catch (error) {
      debugPrint('Failed to play alarm audio: $error');

      if (mounted) {
        setState(() {
          _audioError = 'Could not play the alarm sound.';
        });
      }
    }
  }

  Future<void> _disposeSound() async {
    try {
      await _soundStart;
      await _sound?.dispose();
    } catch (error) {
      debugPrint('Failed to release alarm audio: $error');
    }
  }

  @override
  void dispose() {
    unawaited(_disposeSound());
    super.dispose();
  }

  Future<void> _requestDismissal() async {
    if (!_isRinging || _challengeOpen) return;

    setState(() {
      _challengeOpen = true;
    });

    final solved = await showMathChallenge(
      context,
      question: widget.questionFactory?.call(),
      questionCount: _mathCount,
    );

    if (!mounted) return;

    SessionResult? reward;

    if (solved) {
      try {
        // Stop the Flutter ringtone.
        await _soundStart;
        await _sound?.stop();

        // Load the saved alarm and schedule its next occurrence.
        if (widget.alarmId != null) {
          final alarm = await AlarmDatabase.instance.getAlarmById(
            widget.alarmId!,
          );

          if (alarm != null && alarm.enabled) {
            await AlarmScheduler.instance.scheduleAlarm(alarm);
          }
        }
      } catch (error) {
        debugPrint('Failed to stop or reschedule alarm: $error');

        if (mounted) {
          setState(() {
            _challengeOpen = false;
            _audioError =
                'Could not completely stop the alarm. Please try again.';
          });
        }

        return;
      }

      // record the session only after the alarm stopped successfully.
      // Separate try/catch so a stats failure never keeps the alarm ringing.
      try {
        reward = await ProgressService.instance
            .recordSession(equationsSolved: _mathCount);
      } catch (error) {
        debugPrint('Could not record session: $error');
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

    // show the XP / level-up popup after the screen has updated.
    if (reward != null && mounted) {
      await showSessionReward(context, reward);
    }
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
          title: const Text('Alarm Ringing'),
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
                          ? 'Tap to solve $_mathCount math problems and turn off the alarm.'
                          : 'Challenge completed successfully!',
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
                        style: TextStyle(
                          color: theme.colorScheme.error,
                        ),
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
