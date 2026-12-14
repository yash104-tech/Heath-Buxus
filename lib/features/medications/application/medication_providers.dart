import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/medication_reminder_scheduler.dart';
import '../data/repositories/mock_medication_repository.dart';
import '../domain/medication_models.dart';
import '../domain/medication_repository.dart';

final medicationRepositoryProvider = Provider<MedicationRepository>((ref) {
  return MockMedicationRepository();
});

final medicationReminderSchedulerProvider =
    Provider<MedicationReminderScheduler>((ref) {
      return MedicationReminderScheduler();
    });

final medicationListProvider =
    AsyncNotifierProvider<MedicationListController, List<Medication>>(
      MedicationListController.new,
    );

class MedicationListController extends AsyncNotifier<List<Medication>> {
  @override
  Future<List<Medication>> build() {
    return ref.watch(medicationRepositoryProvider).getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(medicationRepositoryProvider).getAll(),
    );
  }

  Future<void> createMedication(Medication medication) async {
    final created = await ref
        .read(medicationRepositoryProvider)
        .create(medication);
    await ref
        .read(medicationReminderSchedulerProvider)
        .scheduleForMedication(created);
    await refresh();
  }

  Future<void> updateMedication(Medication medication) async {
    await ref.read(medicationRepositoryProvider).update(medication);
    await ref
        .read(medicationReminderSchedulerProvider)
        .scheduleForMedication(medication);
    await refresh();
  }

  Future<void> deleteMedication(String id) async {
    await ref.read(medicationRepositoryProvider).delete(id);
    await ref.read(medicationReminderSchedulerProvider).cancelForMedication(id);
    await refresh();
  }
}

final adherenceLogProvider =
    AsyncNotifierProvider<
      AdherenceLogController,
      List<MedicationAdherenceEntry>
    >(AdherenceLogController.new);

class AdherenceLogController
    extends AsyncNotifier<List<MedicationAdherenceEntry>> {
  @override
  Future<List<MedicationAdherenceEntry>> build() {
    return ref.watch(medicationRepositoryProvider).getAdherenceLog();
  }

  Future<void> markTaken(String medicationId, DateTime scheduledTime) async {
    await ref
        .read(medicationRepositoryProvider)
        .recordAdherence(
          MedicationAdherenceEntry(
            medicationId: medicationId,
            scheduledTime: scheduledTime,
            status: AdherenceStatus.taken,
          ),
        );
    state = await AsyncValue.guard(
      () => ref.read(medicationRepositoryProvider).getAdherenceLog(),
    );
  }

  Future<void> markSkipped(String medicationId, DateTime scheduledTime) async {
    await ref
        .read(medicationRepositoryProvider)
        .recordAdherence(
          MedicationAdherenceEntry(
            medicationId: medicationId,
            scheduledTime: scheduledTime,
            status: AdherenceStatus.skipped,
          ),
        );
    state = await AsyncValue.guard(
      () => ref.read(medicationRepositoryProvider).getAdherenceLog(),
    );
  }
}
