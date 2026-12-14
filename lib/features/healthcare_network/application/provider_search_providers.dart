import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_provider_repository.dart';
import '../domain/provider_models.dart';
import '../domain/provider_repository.dart';

final providerRepositoryProvider = Provider<ProviderRepository>((ref) {
  return MockProviderRepository();
});

class ProviderSearchFilter {
  const ProviderSearchFilter({this.query = '', this.type});
  final String query;
  final ProviderType? type;

  ProviderSearchFilter copyWith({
    String? query,
    ProviderType? type,
    bool clearType = false,
  }) {
    return ProviderSearchFilter(
      query: query ?? this.query,
      type: clearType ? null : (type ?? this.type),
    );
  }
}

final providerSearchFilterProvider = StateProvider<ProviderSearchFilter>((ref) {
  return const ProviderSearchFilter();
});

final providerSearchResultsProvider = FutureProvider<List<HealthcareProvider>>((
  ref,
) async {
  final repo = ref.watch(providerRepositoryProvider);
  final filter = ref.watch(providerSearchFilterProvider);
  return repo.search(query: filter.query, type: filter.type);
});

final providerByIdProvider = FutureProvider.family<HealthcareProvider?, String>(
  (ref, id) async {
    final repo = ref.watch(providerRepositoryProvider);
    return repo.getById(id);
  },
);
