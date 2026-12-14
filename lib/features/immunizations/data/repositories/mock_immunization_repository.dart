import '../../domain/immunization_models.dart';
import '../../domain/immunization_repository.dart';

/// [DEMO DATA] In-memory stand-in for the real Health Buxus Cloud
/// Platform immunization records API.
class MockImmunizationRepository implements ImmunizationRepository {
  int _seq = 3;

  final List<ImmunizationRecord> _records = [
    ImmunizationRecord(
      id: 'imm-1',
      category: VaccineCategory.covid19,
      vaccineName: CovidVaccine.covishield.label,
      doseLabel: '1st Dose',
      administered: true,
      administrationDate: DateTime(2021, 5, 10),
      provider: 'Apollo Hospitals',
      reminderEnabled: false,
    ),
    ImmunizationRecord(
      id: 'imm-2',
      category: VaccineCategory.covid19,
      vaccineName: CovidVaccine.covishield.label,
      doseLabel: '2nd Dose',
      administered: true,
      administrationDate: DateTime(2021, 8, 2),
      provider: 'Apollo Hospitals',
      reminderEnabled: false,
    ),
    ImmunizationRecord(
      id: 'imm-3',
      category: VaccineCategory.other,
      vaccineName: 'Tetanus, diphtheria & acellular pertussis (Tdap)',
      doseLabel: 'Booster',
      administered: false,
      nextDoseDate: DateTime.now().add(const Duration(days: 20)),
      reminderEnabled: true,
    ),
  ];

  @override
  Future<List<ImmunizationRecord>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_records);
  }

  @override
  Future<ImmunizationRecord> add(ImmunizationRecord record) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final created = ImmunizationRecord(
      id: 'imm-${_seq++}',
      category: record.category,
      vaccineName: record.vaccineName,
      doseLabel: record.doseLabel,
      administered: record.administered,
      administrationDate: record.administrationDate,
      nextDoseDate: record.nextDoseDate,
      provider: record.provider,
      certificateImagePath: record.certificateImagePath,
      reminderEnabled: record.reminderEnabled,
      familyMemberId: record.familyMemberId,
    );
    _records.add(created);
    return created;
  }

  @override
  Future<ImmunizationRecord> update(ImmunizationRecord record) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final i = _records.indexWhere((r) => r.id == record.id);
    if (i != -1) _records[i] = record;
    return record;
  }

  @override
  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _records.removeWhere((r) => r.id == id);
  }
}
