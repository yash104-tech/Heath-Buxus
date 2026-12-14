import '../../domain/activity_models.dart';
import '../../domain/activity_repository.dart';

/// [DEMO DATA] In-memory activity/sleep/water store. Replace with a
/// Drift-backed repository (and later a HealthKit/Health Connect-fed
/// one) once those exist — the UI only depends on [ActivityRepository].
class MockActivityRepository implements ActivityRepository {
  int _seq = 100;
  String _nextId() => 'act-${_seq++}';

  final List<ActivityHabit> _habits = [
    const ActivityHabit(
      id: 'habit-1',
      category: ActivityCategory.flexibility,
      name: 'Yoga',
      daysPerWeek: 3,
      sinceMonths: 6,
    ),
    const ActivityHabit(
      id: 'habit-2',
      category: ActivityCategory.aerobic,
      name: 'Walking',
      daysPerWeek: 5,
      sinceMonths: 12,
    ),
  ];

  final List<ActivityLogEntry> _logs = [
    ActivityLogEntry(
      id: 'log-1',
      category: ActivityCategory.aerobic,
      name: 'Running',
      date: DateTime.now().subtract(const Duration(days: 1)),
      durationMinutes: 32,
    ),
    ActivityLogEntry(
      id: 'log-2',
      category: ActivityCategory.aerobic,
      name: 'Walking',
      date: DateTime.now().subtract(const Duration(days: 2)),
      durationMinutes: 45,
    ),
    ActivityLogEntry(
      id: 'log-3',
      category: ActivityCategory.flexibility,
      name: 'Yoga',
      date: DateTime.now().subtract(const Duration(days: 3)),
      durationMinutes: 20,
    ),
  ];

  final List<SleepLogEntry> _sleep = List.generate(
    7,
    (i) => SleepLogEntry(
      id: 'sleep-$i',
      date: DateTime.now().subtract(Duration(days: i)),
      hours: 6.5 + (i % 3) * 0.5,
    ),
  );

  final List<WaterIntakeEntry> _water = List.generate(
    7,
    (i) => WaterIntakeEntry(
      id: 'water-$i',
      date: DateTime.now().subtract(Duration(days: i)),
      milliliters: 1800 + (i % 4) * 200,
    ),
  );

  ActivityGoals _goals = const ActivityGoals();

  @override
  Future<List<ActivityHabit>> getHabits() async => List.unmodifiable(_habits);

  @override
  Future<ActivityHabit> addHabit(ActivityHabit habit) async {
    final created = habit.copyWith();
    _habits.add(
      ActivityHabit(
        id: _nextId(),
        category: created.category,
        name: created.name,
        daysPerWeek: created.daysPerWeek,
        sinceMonths: created.sinceMonths,
      ),
    );
    return _habits.last;
  }

  @override
  Future<ActivityHabit> updateHabit(ActivityHabit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) _habits[index] = habit;
    return habit;
  }

  @override
  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
  }

  @override
  Future<List<ActivityLogEntry>> getLogEntries() async =>
      List.unmodifiable(_logs..sort((a, b) => b.date.compareTo(a.date)));

  @override
  Future<ActivityLogEntry> addLogEntry(ActivityLogEntry entry) async {
    final created = ActivityLogEntry(
      id: _nextId(),
      category: entry.category,
      name: entry.name,
      date: entry.date,
      durationMinutes: entry.durationMinutes,
    );
    _logs.add(created);
    return created;
  }

  @override
  Future<void> deleteLogEntry(String id) async {
    _logs.removeWhere((l) => l.id == id);
  }

  @override
  Future<List<SleepLogEntry>> getSleepEntries() async =>
      List.unmodifiable(_sleep..sort((a, b) => a.date.compareTo(b.date)));

  @override
  Future<SleepLogEntry> addSleepEntry(SleepLogEntry entry) async {
    final created = SleepLogEntry(
      id: _nextId(),
      date: entry.date,
      hours: entry.hours,
    );
    _sleep.add(created);
    return created;
  }

  @override
  Future<List<WaterIntakeEntry>> getWaterEntries() async =>
      List.unmodifiable(_water..sort((a, b) => a.date.compareTo(b.date)));

  @override
  Future<WaterIntakeEntry> addWaterEntry(WaterIntakeEntry entry) async {
    final created = WaterIntakeEntry(
      id: _nextId(),
      date: entry.date,
      milliliters: entry.milliliters,
    );
    _water.add(created);
    return created;
  }

  @override
  Future<ActivityGoals> getGoals() async => _goals;

  @override
  Future<ActivityGoals> updateGoals(ActivityGoals goals) async {
    _goals = goals;
    return _goals;
  }
}
