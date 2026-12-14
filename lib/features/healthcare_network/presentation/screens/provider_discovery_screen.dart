import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/provider_search_providers.dart';
import '../../domain/provider_models.dart';
import '../widgets/sample_data_banner.dart';
import 'provider_detail_screen.dart';

class ProviderDiscoveryScreen extends ConsumerStatefulWidget {
  const ProviderDiscoveryScreen({super.key});

  @override
  ConsumerState<ProviderDiscoveryScreen> createState() =>
      _ProviderDiscoveryScreenState();
}

class _ProviderDiscoveryScreenState
    extends ConsumerState<ProviderDiscoveryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(providerSearchResultsProvider);
    final filter = ref.watch(providerSearchFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Healthcare Network'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: Center(child: HBDemoDataBadge()),
          ),
        ],
      ),
      body: Column(
        children: [
          const SampleProviderBanner(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HBSpacing.lg),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search hospitals, clinics, doctors…',
              ),
              onChanged: (q) => ref
                  .read(providerSearchFilterProvider.notifier)
                  .update((s) => s.copyWith(query: q)),
            ),
          ),
          const SizedBox(height: HBSpacing.md),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: HBSpacing.lg),
              children: [
                _TypeChip(
                  label: 'All',
                  selected: filter.type == null,
                  onTap: () => ref
                      .read(providerSearchFilterProvider.notifier)
                      .update((s) => s.copyWith(clearType: true)),
                ),
                for (final type in ProviderType.values)
                  Padding(
                    padding: const EdgeInsets.only(left: HBSpacing.sm),
                    child: _TypeChip(
                      label: type.label,
                      selected: filter.type == type,
                      onTap: () => ref
                          .read(providerSearchFilterProvider.notifier)
                          .update((s) => s.copyWith(type: type)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: HBSpacing.md),
          Expanded(
            child: HBAsyncValueView(
              value: results,
              onRetry: () => ref.invalidate(providerSearchResultsProvider),
              data: (providers) {
                if (providers.isEmpty) {
                  return const HBEmptyState(
                    icon: Icons.search_off,
                    title: 'No matching providers',
                    message: 'Try a different search term or category.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: HBSpacing.lg),
                  itemCount: providers.length,
                  itemBuilder: (context, index) {
                    final provider = providers[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: HBSpacing.md),
                      child: ListTile(
                        leading: const Icon(Icons.local_hospital_outlined),
                        title: Text(provider.name),
                        subtitle: Text(
                          '${provider.type.label} • ${provider.specialtyOrServices}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProviderDetailScreen(providerId: provider.id),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
