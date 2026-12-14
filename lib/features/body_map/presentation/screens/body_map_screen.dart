import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../application/body_map_providers.dart';
import '../../domain/body_map_models.dart';
import '../widgets/body_silhouette_painter.dart';

/// Fractional (0..1) marker positions over the silhouette's bounding box,
/// hand-tuned to roughly land on each region of [BodySilhouettePainter].
const Map<BodyRegion, Alignment> _markerPositions = {
  BodyRegion.head: Alignment(0, -0.92),
  BodyRegion.chest: Alignment(0, -0.5),
  BodyRegion.abdomen: Alignment(0, -0.15),
  BodyRegion.leftArm: Alignment(-0.78, -0.4),
  BodyRegion.rightArm: Alignment(0.78, -0.4),
  BodyRegion.leftLeg: Alignment(-0.22, 0.65),
  BodyRegion.rightLeg: Alignment(0.22, 0.65),
};

class BodyMapScreen extends ConsumerWidget {
  const BodyMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(bodyMapViewModeProvider);
    final entriesAsync = ref.watch(bodyMapEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Map'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HBSpacing.lg,
                HBSpacing.lg,
                HBSpacing.lg,
                0,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(HBSpacing.md),
                decoration: BoxDecoration(
                  color: HBColors.amber500.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: HBColors.amber500,
                    ),
                    const SizedBox(width: HBSpacing.sm),
                    Expanded(
                      child: Text(
                        'This view organizes your recorded history and general '
                        'screening guidance by body area. It is not a diagnosis and '
                        'does not replace advice from a healthcare professional.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(HBSpacing.lg),
              child: SegmentedButton<BodyMapViewMode>(
                segments: const [
                  ButtonSegment(
                    value: BodyMapViewMode.medicalHistory,
                    label: Text('Medical History'),
                    icon: Icon(Icons.history_outlined),
                  ),
                  ButtonSegment(
                    value: BodyMapViewMode.recommendedTests,
                    label: Text('Recommended Tests'),
                    icon: Icon(Icons.fact_check_outlined),
                  ),
                ],
                selected: {mode},
                onSelectionChanged: (s) =>
                    ref.read(bodyMapViewModeProvider.notifier).state = s.first,
              ),
            ),
            Expanded(
              child: HBAsyncValueView(
                value: entriesAsync,
                onRetry: () => ref.invalidate(bodyMapEntriesProvider),
                data: (entries) => _BodyFigure(mode: mode, entries: entries),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BodyFigure extends StatelessWidget {
  const _BodyFigure({required this.mode, required this.entries});

  final BodyMapViewMode mode;
  final List<BodyMapEntry> entries;

  @override
  Widget build(BuildContext context) {
    final entriesByRegion = <BodyRegion, List<BodyMapEntry>>{};
    for (final e in entries) {
      entriesByRegion.putIfAbsent(e.region, () => []).add(e);
    }

    return Center(
      child: SizedBox(
        width: 260,
        height: 420,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: BodySilhouettePainter(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.18),
                ),
              ),
            ),
            for (final region in BodyRegion.values)
              Align(
                alignment: _markerPositions[region]!,
                child: _RegionMarker(
                  region: region,
                  mode: mode,
                  entries: entriesByRegion[region] ?? const [],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RegionMarker extends StatelessWidget {
  const _RegionMarker({
    required this.region,
    required this.mode,
    required this.entries,
  });

  final BodyRegion region;
  final BodyMapViewMode mode;
  final List<BodyMapEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    final color = mode == BodyMapViewMode.medicalHistory
        ? HBColors.primary
        : HBColors.secondary;

    return GestureDetector(
      onTap: () => _showRegionSheet(context),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
          ],
        ),
      ),
    );
  }

  void _showRegionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: [
            Text(
              region.label,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: HBSpacing.sm),
            Text(
              mode == BodyMapViewMode.medicalHistory
                  ? 'Confirmed history for this area'
                  : 'General screening guidance for this area',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: HBSpacing.lg),
            for (final entry in entries)
              Card(
                child: ListTile(
                  leading: Icon(
                    entry.isConfirmed
                        ? Icons.verified_outlined
                        : Icons.lightbulb_outline,
                    color: entry.isConfirmed
                        ? HBColors.primary
                        : HBColors.secondary,
                  ),
                  title: Text(entry.title),
                  subtitle: Text(
                    entry.date != null
                        ? '${entry.detail}\n${entry.date!.day}/${entry.date!.month}/${entry.date!.year}'
                        : entry.detail,
                  ),
                  isThreeLine: entry.date != null,
                  trailing: TextButton(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(entry.title),
                        content: Text(entry.detail),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                    child: const Text('Details'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
