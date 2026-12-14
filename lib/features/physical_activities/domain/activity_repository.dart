import 'activity_models.dart';

abstract interface class ActivityRepository {
  Future<List<ActivityHabit>> getHabits();
  Future<ActivityHabit> addHabit(ActivityHabit habit);
  Future<ActivityHabit> updateHabit(ActivityHabit habit);
  Future<void> deleteHabit(String id);

  Future<List<ActivityLogEntry>> getLogEntries();
  Future<ActivityLogEntry> addLogEntry(ActivityLogEntry entry);
  Future<void> deleteLogEntry(String id);

  Future<List<SleepLogEntry>> getSleepEntries();
  Future<SleepLogEntry> addSleepEntry(SleepLogEntry entry);

  Future<List<WaterIntakeEntry>> getWaterEntries();
  Future<WaterIntakeEntry> addWaterEntry(WaterIntakeEntry entry);

  Future<ActivityGoals> getGoals();
  Future<ActivityGoals> updateGoals(ActivityGoals goals);
}
