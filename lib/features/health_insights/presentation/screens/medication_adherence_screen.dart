import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../application/health_insights_providers.dart';
import '../../domain/health_metric_models.dart';

class MedicationAdherenceScreen extends ConsumerWidget {
  const MedicationAdherenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adherence = ref.watch(weeklyAdherenceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication Adherence'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView(
        value: adherence,
        onRetry: () => ref.invalidate(weeklyAdherenceProvider),
        data: (summary) => Padding(
          padding: const EdgeInsets.all(HBSpacing.lg),
          child: Column(
            children: [
              Text(
                '${summary.takenPercent.toStringAsFixed(0)}% taken this week',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: HBSpacing.xl),
              SizedBox(
                height: 220,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 50,
                    sections: [
                      PieChartSectionData(
                        value: summary.takenCount.toDouble(),
                        color: HBColors.success,
                        title: '${summary.takenCount}',
                        titleStyle: const TextStyle(color: Colors.white),
                      ),
                      PieChartSectionData(
                        value: summary.skippedCount.toDouble(),
                        color: HBColors.warning,
                        title: '${summary.skippedCount}',
                        titleStyle: const TextStyle(color: Colors.white),
                      ),
                      PieChartSectionData(
                        value: summary.missedCount.toDouble(),
                        color: HBColors.danger,
                        title: '${summary.missedCount}',
                        titleStyle: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: HBSpacing.xl),
              _Legend(summary: summary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.summary});

  final WeeklyAdherenceSummary summary;

  @override
  Widget build(BuildContext context) {
    Widget row(Color color, String label, int count) => Padding(
      padding: const EdgeInsets.symmetric(vertical: HBSpacing.xs),
      child: Row(
        children: [
          Container(width: 12, height: 12, color: color),
          const SizedBox(width: HBSpacing.sm),
          Expanded(child: Text(label)),
          Text('$count'),
        ],
      ),
    );

    return Column(
      children: [
        row(HBColors.success, 'Taken', summary.takenCount),
        row(HBColors.warning, 'Skipped', summary.skippedCount),
        row(HBColors.danger, 'Missed', summary.missedCount),
      ],
    );
  }
}
