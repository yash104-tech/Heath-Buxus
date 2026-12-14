import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_indicator.dart';
import '../../application/health_insights_providers.dart';
import '../../domain/health_metric_models.dart';
import 'metric_detail_screen.dart';
import 'medication_adherence_screen.dart';

class HealthInsightsScreen extends ConsumerWidget {
  const HealthInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesList = ref.watch(metricSeriesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Insights'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView(
        value: seriesList,
        onRetry: () => ref.invalidate(metricSeriesListProvider),
        data: (series) => ListView(
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: [
            HBSectionCard(
              title: 'Medication adherence',
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const MedicationAdherenceScreen(),
                ),
              ),
              child: const Text(
                'This week\'s taken / skipped / missed summary',
              ),
            ),
            const SizedBox(height: HBSpacing.lg),
            Text('Metrics', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: HBSpacing.sm),
            ...series.map((s) => _MetricTile(series: s)),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.series});

  final HealthMetricSeries series;

  @override
  Widget build(BuildContext context) {
    final status = series.latestStatus;
    return Card(
      child: ListTile(
        title: Text(series.name),
        subtitle: Text(
          '${series.latest.value.toStringAsFixed(1)} ${series.unit} • '
          '${series.latest.date.day}/${series.latest.date.month}/${series.latest.date.year}',
        ),
        trailing: status == MetricStatus.none
            ? const Icon(Icons.chevron_right)
            : HBStatusChip(
                label: switch (status) {
                  MetricStatus.normal => 'Normal',
                  MetricStatus.caution => 'Watch',
                  MetricStatus.alert => 'Elevated',
                  MetricStatus.none => '',
                },
                level: switch (status) {
                  MetricStatus.normal => HBStatusLevel.normal,
                  MetricStatus.caution => HBStatusLevel.caution,
                  MetricStatus.alert => HBStatusLevel.alert,
                  MetricStatus.none => HBStatusLevel.normal,
                },
              ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => MetricDetailScreen(series: series)),
        ),
      ),
    );
  }
}
