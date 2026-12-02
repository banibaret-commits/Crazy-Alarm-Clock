class Alarm {
  final int? id;
  final int hour;
  final int minute;
  final List<bool> days;
  final bool enabled;
  final String song;
  final int mathCount;

  const Alarm({
    this.id,
    required this.hour,
    required this.minute,
    required this.days,
    this.enabled = true,
    this.song = 'alarm.m4a',
    this.mathCount = 3,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hour': hour,
      'minute': minute,
      'days': days.map((day) => day ? '1' : '0').join(','),
      'enabled': enabled ? 1 : 0,
      'song': song,
      'math_count': mathCount,
    };
  }

  factory Alarm.fromMap(Map<String, dynamic> map) {
    return Alarm(
      id: map['id'] as int?,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      days: (map['days'] as String)
          .split(',')
          .map((day) => day == '1')
          .toList(),
      enabled: map['enabled'] == 1,
      song: map['song'] as String? ?? 'alarm.m4a',
      mathCount: map['math_count'] as int? ?? 3,
    );
  }

  Alarm copyWith({bool? enabled, String? song, int? mathCount}) {
    return Alarm(
      id: id,
      hour: hour,
      minute: minute,
      days: days,
      enabled: enabled ?? this.enabled,
      song: song ?? this.song,
      mathCount: mathCount ?? this.mathCount,
    );
  }
}