import 'package:audioplayers/audioplayers.dart';

/// Kept independent of the challenge so the real alarm service can replace it.
abstract class AlarmSound {
  Future<void> start();
  Future<void> stop();
  Future<void> dispose();
}

class LoopingAlarmSound implements AlarmSound {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> start() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(AssetSource('sounds/alarm.m4a'));
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
