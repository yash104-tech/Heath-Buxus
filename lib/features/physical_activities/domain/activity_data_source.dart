import 'activity_models.dart';

/// Extension point for pulling activity/sleep/water data from a wearable
/// or platform health store instead of manual logging. Not implemented
/// in this pass — see the architecture's explicit "design for, don't
/// build yet" direction for Apple HealthKit / Android Health Connect.
///
/// TODO(healthkit): implement `HealthKitActivityDataSource` on iOS using
/// the `health` or `healthkit` plugin family, subject to user permission.
/// TODO(health-connect): implement `HealthConnectActivityDataSource` on
/// Android using the `health` plugin's Health Connect support, subject
/// to user permission.
///
/// A real implementation would feed [ActivityLogEntry]/[SleepLogEntry]/
/// [WaterIntakeEntry] into the same repository the manual-entry UI
/// writes to, so the rest of the module doesn't need to know the data's
/// origin.
abstract interface class ActivityDataSource {
  Future<List<ActivityLogEntry>> fetchRecentActivity({required DateTime since});
  Future<List<SleepLogEntry>> fetchRecentSleep({required DateTime since});
}
