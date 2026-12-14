import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_health_insights_repository.dart';
import '../domain/health_insights_repository.dart';
import '../domain/health_metric_models.dart';

final healthInsightsRepositoryProvider = Provider<HealthInsightsRepository>((
  ref,
) {
  return MockHealthInsightsRepository();
});

final metricSeriesListProvider = FutureProvider<List<HealthMetricSeries>>((
  ref,
) {
  return ref.watch(healthInsightsRepositoryProvider).getMetricSeries();
});

final weeklyAdherenceProvider = FutureProvider<WeeklyAdherenceSummary>((ref) {
  return ref.watch(healthInsightsRepositoryProvider).getWeeklyAdherence();
});
