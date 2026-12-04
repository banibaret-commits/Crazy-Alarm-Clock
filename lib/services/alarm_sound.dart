import 'package:audioplayers/audioplayers.dart';

abstract class AlarmSound {
  Future<void> start();
  Future<void> stop();
  Future<void> dispose();
}

class LoopingAlarmSound implements AlarmSound {
  final AudioPlayer _player = AudioPlayer();
  final String song;

  LoopingAlarmSound({this.song = 'alarm.m4a'});

  @override
  Future<void> start() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(AssetSource('sounds/$song'));
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}