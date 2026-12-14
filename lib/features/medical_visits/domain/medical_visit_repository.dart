import 'visit_models.dart';

/// Abstract boundary for Medical Visit persistence. A real implementation
/// talks to the Health Buxus Cloud Platform; until then, screens are
/// wired only against [MockMedicalVisitRepository].
abstract interface class MedicalVisitRepository {
  Future<List<MedicalVisit>> getAll();
  Future<MedicalVisit?> getById(String id);
  Future<MedicalVisit> create(MedicalVisit visit);
  Future<MedicalVisit> update(MedicalVisit visit);
  Future<void> delete(String id);
}
