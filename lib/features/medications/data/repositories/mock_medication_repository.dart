import '../../domain/medication_models.dart';
import '../../domain/medication_repository.dart';

/// [DEMO DATA] In-memory stand-in for the real medications API.
class MockMedicationRepository implements MedicationRepository {
  final List<Medication> _medications = [
    Medication(
      id: 'med-1',
      name: 'Metformin',
      type: MedicineType.tablet,
      doseAmount: '500 mg',
      timesPerDay: 2,
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      durationDays: 30,
      repeatSchedule: RepeatSchedule.oneMonth,
      reminderTimes: const [
        TimeOfDayValue(hour: 8, minute: 0),
        TimeOfDayValue(hour: 20, minute: 0),
      ],
    ),
    Medication(
      id: 'med-2',
      name: 'Cetirizine',
      type: MedicineType.tablet,
      doseAmount: '10 mg',
      timesPerDay: 1,
      startDate: DateTime.now().subtract(const Duration(days: 2)),
      durationDays: 5,
      reminderTimes: const [TimeOfDayValue(hour: 21, minute: 0)],
    ),
  ];

  final List<MedicationAdherenceEntry> _adherenceLog = [];

  @override
  Future<List<Medication>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_medications);
  }

  @override
  Future<Medication> create(Medication medication) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final created = medication.copyWith();
    final withId = Medication(
      id: 'med-${DateTime.now().microsecondsSinceEpoch}',
      name: created.name,
      type: created.type,
      doseAmount: created.doseAmount,
      timesPerDay: created.timesPerDay,
      startDate: created.startDate,
      durationDays: created.durationDays,
      repeatSchedule: created.repeatSchedule,
      reminderTimes: created.reminderTimes,
      alarmEnabled: created.alarmEnabled,
      snoozeDuration: created.snoozeDuration,
      prescriptionImagePath: created.prescriptionImagePath,
    );
    _medications.add(withId);
    return withId;
  }

  @override
  Future<Medication> update(Medication medication) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _medications.indexWhere((m) => m.id == medication.id);
    if (index == -1) throw StateError('Medication ${medication.id} not found');
    _medications[index] = medication;
    return medication;
  }

  @override
  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _medications.removeWhere((m) => m.id == id);
  }

  @override
  Future<List<MedicationAdherenceEntry>> getAdherenceLog() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final sorted = [..._adherenceLog]
      ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
    return sorted;
  }

  @override
  Future<void> recordAdherence(MedicationAdherenceEntry entry) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _adherenceLog.removeWhere(
      (e) =>
          e.medicationId == entry.medicationId &&
          e.scheduledTime == entry.scheduledTime,
    );
    _adherenceLog.add(entry);
  }
}
