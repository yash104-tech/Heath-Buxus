import 'medical_record_models.dart';

/// Boundary for the Medical Records module. A real implementation
/// persists documents to encrypted local storage plus cloud sync (AWS
/// S3), and drives OCR extraction through the Python AI service.
abstract interface class MedicalRecordsRepository {
  Future<List<MedicalRecord>> getRecords();
  Future<MedicalRecord> addRecord(MedicalRecord record);
  Future<MedicalRecord> updateRecord(MedicalRecord record);
  Future<void> deleteRecord(String id);

  /// Kicks off (simulated) OCR extraction for a record's attached
  /// document. Callers must check `subscriptionStateProvider.canUseOcr`
  /// before calling this — the repository itself does not enforce
  /// billing entitlement.
  Future<MedicalRecord> requestOcr(String recordId);
}
