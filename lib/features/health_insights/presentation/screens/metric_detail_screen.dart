import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_indicator.dart';
import '../../domain/health_metric_models.dart';

class MetricDetailScreen extends StatelessWidget {
  const MetricDetailScreen({super.key, required this.series});

  final HealthMetricSeries series;

  @override
  Widget build(BuildContext context) {
    final status = series.latestStatus;
    final comparisonPoint = series.pointApproximatelyMonthsAgo(3);
    final delta = comparisonPoint == null
        ? null
        : series.latest.value - comparisonPoint.value;

    return Scaffold(
      appBar: AppBar(title: Text(series.name)),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                series.latest.value.toStringAsFixed(1),
                style: Theme.of(context).textTheme.displayLarge,
              ),
              const SizedBox(width: HBSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(bottom: HBSpacing.sm),
                child: Text(
                  series.unit,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const Spacer(),
              if (status != MetricStatus.none)
                HBStatusChip(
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
            ],
          ),
          const SizedBox(height: HBSpacing.xl),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 36),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: (series.points.length / 4)
                          .clamp(1, double.infinity)
                          .toDouble(),
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= series.points.length)
                          return const SizedBox.shrink();
                        final d = series.points[i].date;
                        return Text(
                          '${d.day}/${d.month}',
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: HBColors.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    spots: [
                      for (var i = 0; i < series.points.length; i++)
                        FlSpot(i.toDouble(), series.points[i].value),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.xl),
          if (comparisonPoint != null && delta != null)
            HBSectionCard(
              title: 'Compare to ~3 months ago',
              child: Row(
                children: [
                  Expanded(
                    child: _ComparisonValue(
                      label:
                          '${comparisonPoint.date.day}/${comparisonPoint.date.month}',
                      value:
                          '${comparisonPoint.value.toStringAsFixed(1)} ${series.unit}',
                    ),
                  ),
                  Icon(
                    delta == 0
                        ? Icons.remove
                        : (delta > 0
                              ? Icons.arrow_upward
                              : Icons.arrow_downward),
                    color: delta == 0
                        ? HBColors.textSecondary
                        : HBColors.primary,
                  ),
                  Expanded(
                    child: _ComparisonValue(
                      label: 'Latest',
                      value:
                          '${series.latest.value.toStringAsFixed(1)} ${series.unit} '
                          '(${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)})',
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: HBSpacing.xl),
          Container(
            padding: const EdgeInsets.all(HBSpacing.md),
            decoration: BoxDecoration(
              color: HBColors.amber500.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: HBColors.amber500,
                  size: 20,
                ),
                const SizedBox(width: HBSpacing.sm),
                Expanded(
                  child: Text(
                    'This chart shows a trend in your recorded data. It is not a '
                    'diagnosis and does not replace a clinician\'s interpretation.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonValue extends StatelessWidget {
  const _ComparisonValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: HBSpacing.xs),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
