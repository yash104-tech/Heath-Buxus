/// Future-integration-readiness module. Nothing here represents a real,
/// bookable healthcare provider — see [HealthcareProvider.isSampleData],
/// which is always true until a real provider directory backend exists.
enum ProviderType { hospital, clinic, doctor, diagnosticLab, pharmacy }

extension ProviderTypeLabel on ProviderType {
  String get label => switch (this) {
    ProviderType.hospital => 'Hospital',
    ProviderType.clinic => 'Clinic',
    ProviderType.doctor => 'Doctor',
    ProviderType.diagnosticLab => 'Diagnostic Lab',
    ProviderType.pharmacy => 'Pharmacy',
  };
}

class HealthcareProvider {
  const HealthcareProvider({
    required this.id,
    required this.name,
    required this.type,
    required this.specialtyOrServices,
    required this.address,
    required this.city,
    this.isSampleData = true,
  });

  final String id;
  final String name;
  final ProviderType type;
  final String specialtyOrServices;
  final String address;
  final String city;

  /// Always true in this build. A real repository must never set this
  /// to false until it is actually backed by verified, live provider data.
  final bool isSampleData;
}
