import 'health_metric_models.dart';

/// Abstract boundary for sourcing chartable health metrics. A real
/// implementation would aggregate from Personal Health (vitals),
/// Physical Activities, and Medications (adherence) — until those are
/// wired together, screens are driven by [MockHealthInsightsRepository].
abstract interface class HealthInsightsRepository {
  Future<List<HealthMetricSeries>> getMetricSeries();
  Future<WeeklyAdherenceSummary> getWeeklyAdherence();
}
