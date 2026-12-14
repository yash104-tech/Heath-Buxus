import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/activity_providers.dart';
import '../../domain/activity_models.dart';
import 'add_activity_sheet.dart';

class PhysicalActivitiesScreen extends ConsumerStatefulWidget {
  const PhysicalActivitiesScreen({super.key});

  @override
  ConsumerState<PhysicalActivitiesScreen> createState() =>
      _PhysicalActivitiesScreenState();
}

class _PhysicalActivitiesScreenState
    extends ConsumerState<PhysicalActivitiesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Physical Activities'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Log'),
            Tab(text: 'Goals'),
            Tab(text: 'Trends'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_LogTab(), _GoalsTab(), _TrendsTab()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddActivitySheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _LogTab extends ConsumerWidget {
  const _LogTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(activityHabitsProvider);
    final logs = ref.watch(activityLogProvider);

    return ListView(
      padding: const EdgeInsets.all(HBSpacing.lg),
      children: [
        Text(
          'Recurring habits',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: HBSpacing.sm),
        HBAsyncValueView(
          value: habits,
          data: (items) => items.isEmpty
              ? const HBEmptyState(
                  icon: Icons.repeat_outlined,
                  title: 'No recurring habits yet',
                  message:
                      'Add things like "Yoga, 3x/week" to track consistency.',
                )
              : Column(
                  children: items
                      .map(
                        (h) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.repeat),
                            title: Text(h.name),
                            subtitle: Text(
                              '${h.category.label} • ${h.daysPerWeek}x/week • since ${h.sinceMonths} mo',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final ok = await showHBConfirmDialog(
                                  context,
                                  title: 'Remove habit',
                                  message:
                                      'Remove "${h.name}" from your habits?',
                                  destructive: true,
                                );
                                if (ok) {
                                  await ref
                                      .read(activityControllerProvider)
                                      .deleteHabit(h.id);
                                }
                              },
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: HBSpacing.xl),
        Text('Session log', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: HBSpacing.sm),
        HBAsyncValueView(
          value: logs,
          data: (items) => items.isEmpty
              ? const HBEmptyState(
                  icon: Icons.fitness_center_outlined,
                  title: 'No sessions logged yet',
                )
              : Column(
                  children: items
                      .map(
                        (e) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.directions_run),
                            title: Text(e.name),
                            subtitle: Text(
                              '${e.category.label} • ${e.durationMinutes} min • '
                              '${e.date.day}/${e.date.month}/${e.date.year}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final ok = await showHBConfirmDialog(
                                  context,
                                  title: 'Delete entry',
                                  message: 'Delete this session log?',
                                  destructive: true,
                                );
                                if (ok) {
                                  await ref
                                      .read(activityControllerProvider)
                                      .deleteLogEntry(e.id);
                                }
                              },
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class _GoalsTab extends ConsumerWidget {
  const _GoalsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(activityGoalsProvider);
    return HBAsyncValueView(
      value: goals,
      data: (g) => ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.directions_walk),
              title: const Text('Daily activity goal'),
              subtitle: Text('${g.dailyActivityMinutes} minutes'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bedtime_outlined),
              title: const Text('Sleep goal'),
              subtitle: Text('${g.dailySleepHours} hours'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.water_drop_outlined),
              title: const Text('Water intake goal'),
              subtitle: Text('${g.dailyWaterMl} ml'),
            ),
          ),
          const SizedBox(height: HBSpacing.md),
          Text(
            'Tap the + button to log water intake or sleep for today; goals are '
            'fixed defaults in this demo and are not yet editable.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _TrendsTab extends ConsumerWidget {
  const _TrendsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final water = ref.watch(waterLogProvider);
    return HBAsyncValueView(
      value: water,
      data: (entries) {
        if (entries.isEmpty) {
          return const HBEmptyState(
            icon: Icons.show_chart,
            title: 'Not enough data yet',
            message: 'Log water intake to see a 7-day trend.',
          );
        }
        final spots = <FlSpot>[
          for (var i = 0; i < entries.length; i++)
            FlSpot(i.toDouble(), entries[i].milliliters.toDouble()),
        ];
        return Padding(
          padding: const EdgeInsets.all(HBSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Water intake — last 7 days',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: HBSpacing.lg),
              SizedBox(
                height: 220,
                child: LineChart(
                  LineChartData(
                    titlesData: const FlTitlesData(show: false),
                    gridData: const FlGridData(show: true),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        dotData: const FlDotData(show: true),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
