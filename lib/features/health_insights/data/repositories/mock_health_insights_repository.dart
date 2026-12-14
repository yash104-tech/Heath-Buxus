import '../../domain/health_insights_repository.dart';
import '../../domain/health_metric_models.dart';

/// [DEMO DATA] Self-contained demo time-series, shaped the way real
/// vitals/activity/adherence history would look once those modules are
/// connected. Nothing here is derived from a real record.
class MockHealthInsightsRepository implements HealthInsightsRepository {
  List<HealthMetricPoint> _seriesOver(
    int points,
    int daySpacing,
    double Function(int index) valueAt,
  ) {
    final now = DateTime.now();
    return List.generate(points, (i) {
      final date = now.subtract(Duration(days: (points - 1 - i) * daySpacing));
      return HealthMetricPoint(date: date, value: valueAt(i));
    });
  }

  @override
  Future<List<HealthMetricSeries>> getMetricSeries() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return [
      HealthMetricSeries(
        id: 'weight',
        name: 'Weight',
        unit: 'kg',
        points: _seriesOver(
          10,
          12,
          (i) => 74 - i * 0.2 + (i.isEven ? 0.3 : -0.1),
        ),
      ),
      HealthMetricSeries(
        id: 'bp_systolic',
        name: 'Systolic BP',
        unit: 'mmHg',
        normalRange: (low: 90, high: 120),
        points: _seriesOver(
          10,
          12,
          (i) => i == 8 ? 142 : 118 + (i.isOdd ? 4 : -3),
        ),
      ),
      HealthMetricSeries(
        id: 'bp_diastolic',
        name: 'Diastolic BP',
        unit: 'mmHg',
        normalRange: (low: 60, high: 80),
        points: _seriesOver(
          10,
          12,
          (i) => i == 8 ? 92 : 76 + (i.isOdd ? 2 : -2),
        ),
      ),
      HealthMetricSeries(
        id: 'glucose',
        name: 'Blood Glucose',
        unit: 'mg/dL',
        normalRange: (low: 70, high: 99),
        points: _seriesOver(
          8,
          15,
          (i) => i == 6 ? 118 : 92 + (i.isEven ? 5 : -4),
        ),
      ),
      HealthMetricSeries(
        id: 'sleep',
        name: 'Sleep',
        unit: 'hrs',
        points: _seriesOver(12, 7, (i) => 6.5 + (i % 3) * 0.5),
      ),
    ];
  }

  @override
  Future<WeeklyAdherenceSummary> getWeeklyAdherence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const WeeklyAdherenceSummary(
      takenCount: 18,
      skippedCount: 2,
      missedCount: 1,
    );
  }
}
