import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_activity_repository.dart';
import '../domain/activity_models.dart';
import '../domain/activity_repository.dart';

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return MockActivityRepository();
});

final activityHabitsProvider = FutureProvider<List<ActivityHabit>>((ref) {
  return ref.watch(activityRepositoryProvider).getHabits();
});

final activityLogProvider = FutureProvider<List<ActivityLogEntry>>((ref) {
  return ref.watch(activityRepositoryProvider).getLogEntries();
});

final sleepLogProvider = FutureProvider<List<SleepLogEntry>>((ref) {
  return ref.watch(activityRepositoryProvider).getSleepEntries();
});

final waterLogProvider = FutureProvider<List<WaterIntakeEntry>>((ref) {
  return ref.watch(activityRepositoryProvider).getWaterEntries();
});

final activityGoalsProvider = FutureProvider<ActivityGoals>((ref) {
  return ref.watch(activityRepositoryProvider).getGoals();
});

class ActivityController {
  ActivityController(this.ref);
  final Ref ref;

  Future<void> addHabit(ActivityHabit habit) async {
    await ref.read(activityRepositoryProvider).addHabit(habit);
    ref.invalidate(activityHabitsProvider);
  }

  Future<void> deleteHabit(String id) async {
    await ref.read(activityRepositoryProvider).deleteHabit(id);
    ref.invalidate(activityHabitsProvider);
  }

  Future<void> addLogEntry(ActivityLogEntry entry) async {
    await ref.read(activityRepositoryProvider).addLogEntry(entry);
    ref.invalidate(activityLogProvider);
  }

  Future<void> deleteLogEntry(String id) async {
    await ref.read(activityRepositoryProvider).deleteLogEntry(id);
    ref.invalidate(activityLogProvider);
  }

  Future<void> addSleepEntry(SleepLogEntry entry) async {
    await ref.read(activityRepositoryProvider).addSleepEntry(entry);
    ref.invalidate(sleepLogProvider);
  }

  Future<void> addWaterEntry(WaterIntakeEntry entry) async {
    await ref.read(activityRepositoryProvider).addWaterEntry(entry);
    ref.invalidate(waterLogProvider);
  }

  Future<void> updateGoals(ActivityGoals goals) async {
    await ref.read(activityRepositoryProvider).updateGoals(goals);
    ref.invalidate(activityGoalsProvider);
  }
}

final activityControllerProvider = Provider((ref) => ActivityController(ref));
