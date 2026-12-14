import 'immunization_models.dart';

abstract interface class ImmunizationRepository {
  Future<List<ImmunizationRecord>> getAll();
  Future<ImmunizationRecord> add(ImmunizationRecord record);
  Future<ImmunizationRecord> update(ImmunizationRecord record);
  Future<void> delete(String id);
}
