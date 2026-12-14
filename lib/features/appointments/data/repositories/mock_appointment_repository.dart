import '../../domain/appointment_models.dart';
import '../../domain/appointment_repository.dart';

/// [DEMO DATA] In-memory stand-in for the real appointments API.
class MockAppointmentRepository implements AppointmentRepository {
  final List<Appointment> _appointments = [
    Appointment(
      id: 'appt-1',
      doctorName: 'Dr. Sunita Rao',
      specialty: 'Dermatology',
      hospitalName: 'Fortis Hospital',
      dateTime: DateTime.now().add(const Duration(days: 5, hours: 3)),
      notifyEnabled: true,
      notifyLeadTime: AppointmentNotifyLeadTime.oneDay,
    ),
    Appointment(
      id: 'appt-2',
      doctorName: 'Dr. Vikram Shah',
      specialty: 'Orthopedics',
      hospitalName: 'Narayana Health',
      dateTime: DateTime.now().subtract(const Duration(days: 10)),
      status: AppointmentStatus.completed,
    ),
  ];

  @override
  Future<List<Appointment>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_appointments);
  }

  @override
  Future<Appointment?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final matches = _appointments.where((a) => a.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future<Appointment> create(Appointment appointment) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final created = appointment.copyWith();
    final withId = Appointment(
      id: 'appt-${DateTime.now().microsecondsSinceEpoch}',
      doctorName: created.doctorName,
      specialty: created.specialty,
      hospitalName: created.hospitalName,
      dateTime: created.dateTime,
      status: created.status,
      notifyEnabled: created.notifyEnabled,
      notifyLeadTime: created.notifyLeadTime,
      snoozeEnabled: created.snoozeEnabled,
      snoozeDuration: created.snoozeDuration,
    );
    _appointments.add(withId);
    return withId;
  }

  @override
  Future<Appointment> reschedule(
    String id,
    DateTime newDateTime, {
    String? reason,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index == -1) throw StateError('Appointment $id not found');
    final existing = _appointments[index];
    final historyEntry = RescheduleEvent(
      fromDateTime: existing.dateTime,
      toDateTime: newDateTime,
      reason: reason,
    );
    final updated = existing.copyWith(
      dateTime: newDateTime,
      status: AppointmentStatus.rescheduled,
      rescheduleHistory: [...existing.rescheduleHistory, historyEntry],
    );
    _appointments[index] = updated;
    return updated;
  }

  @override
  Future<Appointment> cancel(String id, {required String reason}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index == -1) throw StateError('Appointment $id not found');
    final updated = _appointments[index].copyWith(
      status: AppointmentStatus.cancelled,
      cancellationReason: reason,
    );
    _appointments[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _appointments.removeWhere((a) => a.id == id);
  }
}
