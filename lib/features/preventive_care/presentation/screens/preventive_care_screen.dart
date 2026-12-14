import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../application/preventive_care_providers.dart';
import '../../domain/preventive_care_models.dart';

class PreventiveCareScreen extends ConsumerWidget {
  const PreventiveCareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recsAsync = ref.watch(preventiveRecommendationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preventive Care'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: SafeArea(
        child: HBAsyncValueView(
          value: recsAsync,
          onRetry: () => ref.invalidate(preventiveRecommendationsProvider),
          data: (recs) => _RecommendationsList(recommendations: recs),
        ),
      ),
    );
  }
}

class _RecommendationsList extends ConsumerWidget {
  const _RecommendationsList({required this.recommendations});

  final List<PreventiveRecommendation> recommendations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grouped = <RecommendationCategory, List<PreventiveRecommendation>>{};
    for (final rec in recommendations) {
      grouped.putIfAbsent(rec.category, () => []).add(rec);
    }

    return ListView(
      padding: const EdgeInsets.all(HBSpacing.lg),
      children: [
        Container(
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
                  'These are general educational screening and lifestyle suggestions '
                  'based on age, gender, profession and reported habits. They are not '
                  'personalized clinical advice and should be reviewed with a healthcare '
                  'professional before acting on them.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HBSpacing.lg),
        for (final category in RecommendationCategory.values)
          if (grouped[category] != null) ...[
            Padding(
              padding: const EdgeInsets.only(
                bottom: HBSpacing.sm,
                top: HBSpacing.md,
              ),
              child: Text(
                category.label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final rec in grouped[category]!)
              Card(
                margin: const EdgeInsets.only(bottom: HBSpacing.sm),
                child: ListTile(
                  leading: Icon(
                    rec.isOverdue
                        ? Icons.warning_amber_outlined
                        : Icons.shield_outlined,
                    color: rec.isOverdue ? HBColors.danger : HBColors.primary,
                  ),
                  title: Text(rec.title),
                  subtitle: Text(
                    [
                      rec.reason,
                      rec.recommendedFrequency,
                      if (rec.lastDoneOn != null)
                        'Last done: ${_formatDate(rec.lastDoneOn!)}',
                      if (rec.nextDueOn != null)
                        'Next due: ${_formatDate(rec.nextDueOn!)}${rec.isOverdue ? ' (overdue)' : ''}',
                    ].join('\n'),
                  ),
                  isThreeLine: true,
                  trailing: TextButton(
                    onPressed: () => ref
                        .read(preventiveCareControllerProvider.notifier)
                        .markDone(rec.id),
                    child: const Text('Mark done'),
                  ),
                ),
              ),
          ],
      ],
    );
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
