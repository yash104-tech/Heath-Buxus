import 'dart:math';

import '../../domain/conditions_models.dart';
import '../../domain/medical_contacts_models.dart';
import '../../domain/personal_health_repository.dart';
import '../../domain/vitals_models.dart';

/// [DEMO DATA] In-memory repository seeded with realistic-looking sample
/// data so the My Health screens aren't empty on first run. Replace with
/// a Drift-backed (local) + Dio-backed (sync) implementation once the
/// local database and Cloud Platform API exist.
class MockPersonalHealthRepository implements PersonalHealthRepository {
  final _random = Random();
  String _newId() => 'id-${_random.nextInt(1 << 31)}';

  final List<VitalsEntry> _vitals = [
    VitalsEntry(
      id: 'vitals-1',
      recordedAt: DateTime.now().subtract(const Duration(days: 30)),
      heightCm: 175,
      weightKg: 74,
      systolic: 128,
      diastolic: 84,
      pulseRateBpm: 76,
      spo2Percent: 98,
      temperatureC: 36.8,
      isDiabetic: false,
      fastingSugarMgDl: 92,
    ),
    VitalsEntry(
      id: 'vitals-2',
      recordedAt: DateTime.now().subtract(const Duration(days: 10)),
      heightCm: 175,
      weightKg: 72,
      systolic: 122,
      diastolic: 80,
      pulseRateBpm: 72,
      spo2Percent: 98,
      temperatureC: 36.6,
      isDiabetic: false,
      fastingSugarMgDl: 88,
    ),
  ];

  final List<MedicalCondition> _conditions = [
    const MedicalCondition(id: 'cond-1', name: 'Seasonal allergic rhinitis'),
  ];

  final List<FamilyMedicalHistoryEntry> _familyHistory = [
    const FamilyMedicalHistoryEntry(
      id: 'fh-1',
      condition: 'Type 2 Diabetes',
      relationship: 'Father',
    ),
  ];

  final List<Allergy> _allergies = [
    const Allergy(
      id: 'allergy-1',
      allergen: 'Peanuts',
      type: AllergenType.food,
      severity: AllergySeverity.moderate,
      symptoms: 'Hives, mild swelling',
      observedSince: '10 years',
    ),
  ];

  final List<Habit> _habits = [];

  MenstrualInfo? _menstrualInfo;

  MedicalContacts _medicalContacts = const MedicalContacts(
    familyDoctorName: 'Dr. Priya Sharma',
    familyDoctorContact: '+91 98200 11223',
    preferredHospitalName: 'Lakeview Multi-Specialty Hospital',
    preferredHospitalAddress: 'MG Road, Bengaluru',
    preferredDoctors: [
      DoctorContact(
        id: 'doc-1',
        name: 'Dr. Priya Sharma',
        specialty: 'General Medicine',
      ),
    ],
  );

  Future<void> _latency() => Future.delayed(const Duration(milliseconds: 250));

  @override
  Future<List<VitalsEntry>> getVitalsEntries() async {
    await _latency();
    return List.unmodifiable(
      _vitals..sort((a, b) => b.recordedAt.compareTo(a.recordedAt)),
    );
  }

  @override
  Future<VitalsEntry> addVitalsEntry(VitalsEntry entry) async {
    await _latency();
    final withId = VitalsEntry(
      id: _newId(),
      recordedAt: entry.recordedAt,
      heightCm: entry.heightCm,
      weightKg: entry.weightKg,
      systolic: entry.systolic,
      diastolic: entry.diastolic,
      pulseRateBpm: entry.pulseRateBpm,
      spo2Percent: entry.spo2Percent,
      temperatureC: entry.temperatureC,
      isDiabetic: entry.isDiabetic,
      fastingSugarMgDl: entry.fastingSugarMgDl,
      ppbsMgDl: entry.ppbsMgDl,
      grbsMgDl: entry.grbsMgDl,
      hba1cPercent: entry.hba1cPercent,
      eyesight: entry.eyesight,
    );
    _vitals.add(withId);
    return withId;
  }

  @override
  Future<void> deleteVitalsEntry(String id) async {
    await _latency();
    _vitals.removeWhere((e) => e.id == id);
  }

  @override
  Future<List<MedicalCondition>> getConditions() async {
    await _latency();
    return List.unmodifiable(_conditions);
  }

  @override
  Future<MedicalCondition> addCondition(MedicalCondition condition) async {
    await _latency();
    final withId = MedicalCondition(
      id: _newId(),
      name: condition.name,
      documentRef: condition.documentRef,
    );
    _conditions.add(withId);
    return withId;
  }

  @override
  Future<void> deleteCondition(String id) async {
    await _latency();
    _conditions.removeWhere((c) => c.id == id);
  }

  @override
  Future<List<FamilyMedicalHistoryEntry>> getFamilyHistory() async {
    await _latency();
    return List.unmodifiable(_familyHistory);
  }

  @override
  Future<FamilyMedicalHistoryEntry> addFamilyHistory(
    FamilyMedicalHistoryEntry entry,
  ) async {
    await _latency();
    final withId = FamilyMedicalHistoryEntry(
      id: _newId(),
      condition: entry.condition,
      relationship: entry.relationship,
    );
    _familyHistory.add(withId);
    return withId;
  }

  @override
  Future<void> deleteFamilyHistory(String id) async {
    await _latency();
    _familyHistory.removeWhere((f) => f.id == id);
  }

  @override
  Future<List<Allergy>> getAllergies() async {
    await _latency();
    return List.unmodifiable(_allergies);
  }

  @override
  Future<Allergy> addAllergy(Allergy allergy) async {
    await _latency();
    final withId = Allergy(
      id: _newId(),
      allergen: allergy.allergen,
      type: allergy.type,
      severity: allergy.severity,
      symptoms: allergy.symptoms,
      observedSince: allergy.observedSince,
    );
    _allergies.add(withId);
    return withId;
  }

  @override
  Future<void> deleteAllergy(String id) async {
    await _latency();
    _allergies.removeWhere((a) => a.id == id);
  }

  @override
  Future<List<Habit>> getHabits() async {
    await _latency();
    return List.unmodifiable(_habits);
  }

  @override
  Future<Habit> addHabit(Habit habit) async {
    await _latency();
    final withId = Habit(
      id: _newId(),
      type: habit.type,
      quantityPerDay: habit.quantityPerDay,
      sinceDescription: habit.sinceDescription,
    );
    _habits.add(withId);
    return withId;
  }

  @override
  Future<void> deleteHabit(String id) async {
    await _latency();
    _habits.removeWhere((h) => h.id == id);
  }

  @override
  Future<MenstrualInfo?> getMenstrualInfo() async {
    await _latency();
    return _menstrualInfo;
  }

  @override
  Future<MenstrualInfo> updateMenstrualInfo(MenstrualInfo info) async {
    await _latency();
    _menstrualInfo = info;
    return info;
  }

  @override
  Future<MedicalContacts> getMedicalContacts() async {
    await _latency();
    return _medicalContacts;
  }

  @override
  Future<MedicalContacts> updateMedicalContacts(
    MedicalContacts contacts,
  ) async {
    await _latency();
    _medicalContacts = contacts;
    return contacts;
  }
}
