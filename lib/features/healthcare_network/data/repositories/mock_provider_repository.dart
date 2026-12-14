import '../../domain/provider_models.dart';
import '../../domain/provider_repository.dart';

/// [DEMO DATA] Every entry here is a fabricated sample for UI preview
/// only. None of these names, addresses or services represent a real,
/// bookable healthcare provider.
class MockProviderRepository implements ProviderRepository {
  static final List<HealthcareProvider> _providers = [
    const HealthcareProvider(
      id: 'p1',
      name: 'Sample City General Hospital',
      type: ProviderType.hospital,
      specialtyOrServices: 'Multi-specialty, Emergency Care',
      address: '12 Placeholder Road',
      city: 'Sampletown',
    ),
    const HealthcareProvider(
      id: 'p2',
      name: 'Dr. A. Placeholder',
      type: ProviderType.doctor,
      specialtyOrServices: 'Cardiology',
      address: '4 Demo Avenue, Suite 2',
      city: 'Sampletown',
    ),
    const HealthcareProvider(
      id: 'p3',
      name: 'Sampletown Family Clinic',
      type: ProviderType.clinic,
      specialtyOrServices: 'General Medicine, Pediatrics',
      address: '9 Mockup Street',
      city: 'Sampletown',
    ),
    const HealthcareProvider(
      id: 'p4',
      name: 'Sample Diagnostics Lab',
      type: ProviderType.diagnosticLab,
      specialtyOrServices: 'Blood tests, Imaging',
      address: '3 Example Lane',
      city: 'Sampletown',
    ),
    const HealthcareProvider(
      id: 'p5',
      name: 'Placeholder Pharmacy',
      type: ProviderType.pharmacy,
      specialtyOrServices: 'Prescription fulfillment',
      address: '7 Fictitious Boulevard',
      city: 'Sampletown',
    ),
  ];

  @override
  Future<List<HealthcareProvider>> search({
    String query = '',
    ProviderType? type,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _providers.where((p) {
      final matchesQuery =
          query.isEmpty ||
          p.name.toLowerCase().contains(query.toLowerCase()) ||
          p.specialtyOrServices.toLowerCase().contains(query.toLowerCase());
      final matchesType = type == null || p.type == type;
      return matchesQuery && matchesType;
    }).toList();
  }

  @override
  Future<HealthcareProvider?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _providers.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
