import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/provider_search_providers.dart';
import '../../domain/provider_models.dart';
import '../widgets/sample_data_banner.dart';

class ProviderDetailScreen extends ConsumerWidget {
  const ProviderDetailScreen({super.key, required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerByIdProvider(providerId));

    return Scaffold(
      appBar: AppBar(title: const Text('Provider')),
      body: HBAsyncValueView(
        value: providerAsync,
        data: (provider) {
          if (provider == null) {
            return const HBEmptyState(
              icon: Icons.error_outline,
              title: 'Provider not found',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(HBSpacing.lg),
            children: [
              const SampleProviderBanner(),
              Text(
                provider.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: HBSpacing.xs),
              Text(
                provider.type.label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: HBSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(HBSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow(
                        icon: Icons.medical_services_outlined,
                        text: provider.specialtyOrServices,
                      ),
                      const SizedBox(height: HBSpacing.sm),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        text: '${provider.address}, ${provider.city}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: HBSpacing.xl),
              ElevatedButton.icon(
                icon: const Icon(Icons.event_busy_outlined),
                label: const Text('Book appointment'),
                onPressed: () => showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Not yet available'),
                    content: const Text(
                      'Real appointment booking with healthcare providers is not available '
                      'yet. This screen previews the planned experience using sample data '
                      'only.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: HBSpacing.sm),
        Expanded(child: Text(text)),
      ],
    );
  }
}
