import 'appointment_models.dart';

abstract interface class AppointmentRepository {
  Future<List<Appointment>> getAll();
  Future<Appointment?> getById(String id);
  Future<Appointment> create(Appointment appointment);
  Future<Appointment> reschedule(
    String id,
    DateTime newDateTime, {
    String? reason,
  });
  Future<Appointment> cancel(String id, {required String reason});
  Future<void> delete(String id);
}
