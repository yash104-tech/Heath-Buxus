import 'medication_models.dart';

abstract interface class MedicationRepository {
  Future<List<Medication>> getAll();
  Future<Medication> create(Medication medication);
  Future<Medication> update(Medication medication);
  Future<void> delete(String id);

  /// Adherence log entries across all medications, most recent first.
  Future<List<MedicationAdherenceEntry>> getAdherenceLog();
  Future<void> recordAdherence(MedicationAdherenceEntry entry);
}
