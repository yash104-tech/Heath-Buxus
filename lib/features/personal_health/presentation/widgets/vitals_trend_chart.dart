import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../domain/vitals_models.dart';

/// A simple line chart of systolic/diastolic blood pressure over time.
/// Shown only when at least two entries have a BP reading; otherwise the
/// caller should show a plain list instead (not enough points for a
/// meaningful trend).
class BloodPressureTrendChart extends StatelessWidget {
  const BloodPressureTrendChart({super.key, required this.entries});

  final List<VitalsEntry> entries;

  @override
  Widget build(BuildContext context) {
    final withBp = entries.where((e) => e.hasBloodPressure).toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    final systolicSpots = <FlSpot>[];
    final diastolicSpots = <FlSpot>[];
    for (var i = 0; i < withBp.length; i++) {
      systolicSpots.add(FlSpot(i.toDouble(), withBp[i].systolic!.toDouble()));
      diastolicSpots.add(FlSpot(i.toDouble(), withBp[i].diastolic!.toDouble()));
    }

    return SizedBox(
      height: 160,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: systolicSpots,
              isCurved: true,
              color: HBColors.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
            LineChartBarData(
              spots: diastolicSpots,
              isCurved: true,
              color: HBColors.secondary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }
}
