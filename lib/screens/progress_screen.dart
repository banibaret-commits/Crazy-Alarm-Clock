import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/progress_models.dart';
import '../services/progress_service.dart';
import '../services/xp_system.dart';

/// Progress & statistics screen.
///
/// [alarmCountLoader] is injected so this screen does not depend on the alarm
/// database directly, e.g.
/// `alarmCountLoader: () async => (await AlarmDatabase.instance.getAlarms()).length`
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, this.alarmCountLoader, this.service});

  final Future<int> Function()? alarmCountLoader;
  final ProgressService? service;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late final ProgressService _service = widget.service ?? ProgressService.instance;

  ProgressStats _stats = ProgressStats.empty;
  int _alarmCount = 0;
  bool _loading = true;
  String? _error;

  /// 0 = the 7 days ending today, -1 = the 7 days before that, ...
  int _weekOffset = 0;
  late DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final stats = await _service.loadStats();
      final count = await widget.alarmCountLoader?.call() ?? 0;
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _alarmCount = count;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load progress: $e';
      });
    }
  }

  Future<void> _addTestSession() async {
    await _service.recordSession(equationsSolved: 3);
    await _load();
  }

  Future<void> _reset() async {
    await _service.clearAll();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress'),
        actions: [
          if (kDebugMode)
            PopupMenuButton<String>(
              tooltip: 'Debug tools',
              onSelected: (v) => v == 'add' ? _addTestSession() : _reset(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'add', child: Text('Add test session')),
                PopupMenuItem(value: 'reset', child: Text('Reset progress')),
              ],
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      _LevelCard(info: XpSystem.levelForXp(_stats.totalXp), totalXp: _stats.totalXp),
                      const SizedBox(height: 16),
                      _StatGrid(stats: _stats, alarmCount: _alarmCount),
                      const SizedBox(height: 16),
                      _buildBarCard(context),
                      const SizedBox(height: 16),
                      _buildCalendarCard(context),
                      const SizedBox(height: 16),
                      _BadgesCard(stats: _stats),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  // ---------------------------------------------------------------- bar chart

  Widget _buildBarCard(BuildContext context) {
    final today = dayOnly(DateTime.now());
    final end = DateTime(today.year, today.month, today.day + _weekOffset * 7);
    final days = List.generate(
      7,
      (i) => DateTime(end.year, end.month, end.day - 6 + i),
    );
    final values = days.map((d) => _stats.equationsByDay[d] ?? 0).toList();
    final start = days.first;

    return _SectionCard(
      title: 'Equations solved',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Previous week',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _weekOffset--),
          ),
          IconButton(
            tooltip: 'Next week',
            icon: const Icon(Icons.chevron_right),
            onPressed: _weekOffset < 0 ? () => setState(() => _weekOffset++) : null,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_monthNames[start.month - 1]} ${start.day} – ${_monthNames[end.month - 1]} ${end.day}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          _BarChart(days: days, values: values, today: today),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- calendar

  Widget _buildCalendarCard(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth =
        _calendarMonth.year == now.year && _calendarMonth.month == now.month;

    return _SectionCard(
      title: 'Wake-up calendar',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Previous month',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _calendarMonth =
                DateTime(_calendarMonth.year, _calendarMonth.month - 1)),
          ),
          IconButton(
            tooltip: 'Next month',
            icon: const Icon(Icons.chevron_right),
            onPressed: isCurrentMonth
                ? null
                : () => setState(() => _calendarMonth =
                    DateTime(_calendarMonth.year, _calendarMonth.month + 1)),
          ),
        ],
      ),
      child: _MonthCalendar(
        month: _calendarMonth,
        sessionsByDay: _stats.sessionsByDay,
        today: dayOnly(now),
      ),
    );
  }
}

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

// ================================================================ widgets

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: Theme.of(context).textTheme.titleMedium),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            Padding(padding: const EdgeInsets.only(right: 8), child: child),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.info, required this.totalXp});

  final LevelInfo info;
  final int totalXp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: scheme.primary,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('LVL',
                          style: TextStyle(fontSize: 11, color: scheme.onPrimary)),
                      Text('${info.level}',
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: scheme.onPrimary)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(info.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('$totalXp XP total'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: info.progress),
                duration: const Duration(milliseconds: 600),
                builder: (_, value, __) =>
                    LinearProgressIndicator(value: value, minHeight: 14),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${info.xpIntoLevel} / ${info.xpForNextLevel} XP to level ${info.level + 1}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats, required this.alarmCount});

  final ProgressStats stats;
  final int alarmCount;

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatTile(Icons.local_fire_department, Colors.deepOrange, '${stats.currentStreak}', 'Day streak'),
      _StatTile(Icons.emoji_events, Colors.amber.shade700, '${stats.longestStreak}', 'Best streak'),
      _StatTile(Icons.alarm, Colors.blue, '$alarmCount', 'Alarms'),
      _StatTile(Icons.calculate, Colors.green, '${stats.totalEquations}', 'Equations solved'),
      _StatTile(Icons.wb_sunny, Colors.orange, '${stats.totalSessions}', 'Sessions done'),
      _StatTile(Icons.bolt, Colors.purple, '${stats.totalXp}', 'Total XP'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: items,
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.icon, this.color, this.value, this.label);

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(value,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.days, required this.values, required this.today});

  final List<DateTime> days;
  final List<int> values;
  final DateTime today;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const double _maxBarHeight = 110;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = values.fold<int>(0, (m, v) => v > m ? v : m);

    return SizedBox(
      height: _maxBarHeight + 52,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${values[i]}', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end: maxValue == 0 ? 0 : values[i] / maxValue * _maxBarHeight,
                    ),
                    duration: const Duration(milliseconds: 500),
                    builder: (_, h, __) => Container(
                      width: 22,
                      height: h < 3 ? 3 : h,
                      decoration: BoxDecoration(
                        color: values[i] == 0
                            ? scheme.surfaceContainerHighest
                            : (days[i] == today ? scheme.tertiary : scheme.primary),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _letters[days[i].weekday - 1],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight:
                              days[i] == today ? FontWeight.bold : FontWeight.normal,
                        ),
                  ),
                  Text('${days[i].day}',
                      style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.sessionsByDay,
    required this.today,
  });

  final DateTime month;
  final Map<DateTime, int> sessionsByDay;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = DateTime(month.year, month.month, 1).weekday % 7; // Sunday first
    final cellCount = ((leading + daysInMonth + 6) ~/ 7) * 7;

    return Column(
      children: [
        Text('${_monthNames[month.month - 1]} ${month.year}',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final l in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
              Expanded(
                child: Center(
                  child: Text(l, style: Theme.of(context).textTheme.labelSmall),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < cellCount; i++)
              Builder(builder: (_) {
                final dayNum = i - leading + 1;
                if (dayNum < 1 || dayNum > daysInMonth) return const SizedBox.shrink();
                final date = DateTime(month.year, month.month, dayNum);
                final count = sessionsByDay[date] ?? 0;
                final isToday = date == today;
                final done = count > 0;
                return Padding(
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done
                          ? scheme.primary.withValues(alpha: count >= 2 ? 1.0 : 0.7)
                          : null,
                      border: isToday
                          ? Border.all(color: scheme.tertiary, width: 2)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: done
                        ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
                        : Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 12,
                              color: date.isAfter(today)
                                  ? scheme.onSurface.withValues(alpha: 0.35)
                                  : scheme.onSurface,
                            ),
                          ),
                  ),
                );
              }),
          ],
        ),
      ],
    );
  }
}

class _Badge {
  const _Badge(this.icon, this.title, this.description, this.unlocked);
  final IconData icon;
  final String title;
  final String description;
  final bool unlocked;
}

class _BadgesCard extends StatelessWidget {
  const _BadgesCard({required this.stats});

  final ProgressStats stats;

  @override
  Widget build(BuildContext context) {
    final level = XpSystem.levelForXp(stats.totalXp).level;
    final best = stats.longestStreak;
    final badges = [
      _Badge(Icons.wb_twilight, 'First Wake-up', 'Complete 1 session', stats.totalSessions >= 1),
      _Badge(Icons.local_fire_department, 'On Fire', '3-day streak', best >= 3),
      _Badge(Icons.whatshot, 'Week Warrior', '7-day streak', best >= 7),
      _Badge(Icons.calculate, 'Number Cruncher', 'Solve 50 equations', stats.totalEquations >= 50),
      _Badge(Icons.psychology, 'Math Machine', 'Solve 200 equations', stats.totalEquations >= 200),
      _Badge(Icons.military_tech, 'Level 5', 'Reach level 5', level >= 5),
    ];
    final scheme = Theme.of(context).colorScheme;

    return _SectionCard(
      title: 'Achievements',
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final b in badges)
              Tooltip(
                message: b.description,
                child: Container(
                  width: 96,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    color: b.unlocked
                        ? scheme.secondaryContainer
                        : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(b.unlocked ? b.icon : Icons.lock_outline,
                          size: 28,
                          color: b.unlocked ? scheme.primary : scheme.outline),
                      const SizedBox(height: 4),
                      Text(b.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: b.unlocked ? null : scheme.outline,
                              )),
                      Text(b.description,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.outline,
                              )),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
