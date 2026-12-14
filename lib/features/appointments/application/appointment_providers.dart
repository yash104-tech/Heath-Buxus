import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_appointment_repository.dart';
import '../domain/appointment_models.dart';
import '../domain/appointment_repository.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  return MockAppointmentRepository();
});

final appointmentListProvider =
    AsyncNotifierProvider<AppointmentListController, List<Appointment>>(
      AppointmentListController.new,
    );

class AppointmentListController extends AsyncNotifier<List<Appointment>> {
  @override
  Future<List<Appointment>> build() {
    return ref.watch(appointmentRepositoryProvider).getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(appointmentRepositoryProvider).getAll(),
    );
  }

  Future<void> createAppointment(Appointment appointment) async {
    await ref.read(appointmentRepositoryProvider).create(appointment);
    await refresh();
  }

  Future<void> reschedule(
    String id,
    DateTime newDateTime, {
    String? reason,
  }) async {
    await ref
        .read(appointmentRepositoryProvider)
        .reschedule(id, newDateTime, reason: reason);
    await refresh();
  }

  Future<void> cancel(String id, {required String reason}) async {
    await ref.read(appointmentRepositoryProvider).cancel(id, reason: reason);
    await refresh();
  }

  Future<void> deleteAppointment(String id) async {
    await ref.read(appointmentRepositoryProvider).delete(id);
    await refresh();
  }
}
