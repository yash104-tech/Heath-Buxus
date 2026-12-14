import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/health_insights/presentation/screens/health_insights_screen.dart';
import 'package:health_buxus/features/health_insights/presentation/screens/metric_detail_screen.dart';
import 'package:health_buxus/features/health_insights/domain/health_metric_models.dart';

void main() {
  testWidgets('Health Insights lists demo metrics', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HealthInsightsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Systolic BP'), findsOneWidget);
    expect(find.text('Medication adherence'), findsOneWidget);
  });

  testWidgets('metric detail shows the not-a-diagnosis disclaimer', (
    tester,
  ) async {
    final series = HealthMetricSeries(
      id: 'test',
      name: 'Test Metric',
      unit: 'u',
      points: [
        HealthMetricPoint(date: DateTime(2026, 1, 1), value: 10),
        HealthMetricPoint(date: DateTime(2026, 2, 1), value: 12),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: MetricDetailScreen(series: series)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('not a diagnosis'), findsOneWidget);
  });
}
