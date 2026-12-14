import '../../domain/medical_visit_repository.dart';
import '../../domain/visit_models.dart';

/// [DEMO DATA] In-memory stand-in for the real visits API. Seeded with a
/// couple of sample visits so the list screen isn't empty on first run.
class MockMedicalVisitRepository implements MedicalVisitRepository {
  final List<MedicalVisit> _visits = [
    MedicalVisit(
      id: 'visit-1',
      dateTime: DateTime.now().add(const Duration(days: 3, hours: 2)),
      doctorName: 'Dr. Anjali Mehta',
      specialty: 'Cardiology',
      hospitalName: 'Apollo Hospital',
      hospitalAddress: 'Bannerghatta Road, Bengaluru',
      symptoms: 'Routine follow-up for blood pressure',
      notifyEnabled: true,
      notifyLeadTime: NotifyLeadTime.twoHours,
    ),
    MedicalVisit(
      id: 'visit-2',
      dateTime: DateTime.now().subtract(const Duration(days: 20)),
      doctorName: 'Dr. Rakesh Iyer',
      specialty: 'General Medicine',
      hospitalName: 'Manipal Hospital',
      hospitalAddress: 'Old Airport Road, Bengaluru',
      symptoms: 'Fever and body ache',
      notes: 'Prescribed antibiotics for 5 days. Fully recovered.',
    ),
  ];

  @override
  Future<List<MedicalVisit>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_visits);
  }

  @override
  Future<MedicalVisit?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _visits.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<MedicalVisit> create(MedicalVisit visit) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final withId = visit.copyWith();
    final created = MedicalVisit(
      id: 'visit-${DateTime.now().microsecondsSinceEpoch}',
      dateTime: withId.dateTime,
      doctorName: withId.doctorName,
      specialty: withId.specialty,
      hospitalName: withId.hospitalName,
      hospitalAddress: withId.hospitalAddress,
      symptoms: withId.symptoms,
      notifyEnabled: withId.notifyEnabled,
      notifyLeadTime: withId.notifyLeadTime,
      snoozeEnabled: withId.snoozeEnabled,
      snoozeDuration: withId.snoozeDuration,
      linkedRecordIds: withId.linkedRecordIds,
      notes: withId.notes,
    );
    _visits.add(created);
    return created;
  }

  @override
  Future<MedicalVisit> update(MedicalVisit visit) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _visits.indexWhere((v) => v.id == visit.id);
    if (index == -1) throw StateError('Visit ${visit.id} not found');
    _visits[index] = visit;
    return visit;
  }

  @override
  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _visits.removeWhere((v) => v.id == id);
  }
}
