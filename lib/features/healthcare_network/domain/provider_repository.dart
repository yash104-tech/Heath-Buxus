import 'provider_models.dart';

/// Boundary for provider discovery. A real implementation would call a
/// verified hospital/clinic/pharmacy directory API — until one exists,
/// only [MockProviderRepository] is wired in, and every result it
/// returns carries isSampleData = true.
abstract interface class ProviderRepository {
  Future<List<HealthcareProvider>> search({
    String query = '',
    ProviderType? type,
  });
  Future<HealthcareProvider?> getById(String id);
}
