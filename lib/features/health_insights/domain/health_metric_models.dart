/// One measured point in a metric's history.
class HealthMetricPoint {
  const HealthMetricPoint({required this.date, required this.value});
  final DateTime date;
  final double value;
}

/// A named, chartable health metric over time (weight, BP, glucose, etc.).
/// Mirrors the shape vitals/activity/medication-adherence data would take
/// once those modules expose real history — this module only visualizes,
/// it never invents a reading that wasn't recorded elsewhere.
class HealthMetricSeries {
  const HealthMetricSeries({
    required this.id,
    required this.name,
    required this.unit,
    required this.points,
    this.normalRange,
  });

  final String id;
  final String name;
  final String unit;
  final List<HealthMetricPoint> points;

  /// Inclusive normal range, if clinically meaningful for this metric
  /// (e.g. BP, glucose). Null for metrics like sleep or activity minutes
  /// where there's no single "normal" to compare against.
  final ({double low, double high})? normalRange;

  HealthMetricPoint get latest => points.last;

  HealthMetricPoint? pointApproximatelyMonthsAgo(int months) {
    if (points.isEmpty) return null;
    final target = DateTime.now().subtract(Duration(days: months * 30));
    return points.reduce(
      (a, b) =>
          (a.date.difference(target).abs() < b.date.difference(target).abs())
          ? a
          : b,
    );
  }

  /// Classification of the latest value against [normalRange], purely for
  /// a visual status chip — this is not a diagnosis.
  MetricStatus get latestStatus {
    final range = normalRange;
    if (range == null) return MetricStatus.none;
    final value = latest.value;
    if (value < range.low || value > range.high) {
      final distance = value < range.low
          ? range.low - value
          : value - range.high;
      final span = range.high - range.low;
      return (span > 0 && distance > span * 0.3)
          ? MetricStatus.alert
          : MetricStatus.caution;
    }
    return MetricStatus.normal;
  }
}

enum MetricStatus { normal, caution, alert, none }

enum AdherenceStatus { taken, skipped, missed }

/// [DEMO DATA] Self-contained weekly medication-adherence summary, shaped
/// the way the real Medications module's adherence log would feed this
/// screen once wired up.
class WeeklyAdherenceSummary {
  const WeeklyAdherenceSummary({
    required this.takenCount,
    required this.skippedCount,
    required this.missedCount,
  });

  final int takenCount;
  final int skippedCount;
  final int missedCount;

  int get total => takenCount + skippedCount + missedCount;
  double get takenPercent => total == 0 ? 0 : takenCount / total * 100;
}
