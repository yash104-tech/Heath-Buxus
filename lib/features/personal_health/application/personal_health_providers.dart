import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_personal_health_repository.dart';
import '../domain/conditions_models.dart';
import '../domain/medical_contacts_models.dart';
import '../domain/personal_health_repository.dart';
import '../domain/vitals_models.dart';

final personalHealthRepositoryProvider = Provider<PersonalHealthRepository>((
  ref,
) {
  return MockPersonalHealthRepository();
});

class VitalsController extends AsyncNotifier<List<VitalsEntry>> {
  @override
  Future<List<VitalsEntry>> build() =>
      ref.watch(personalHealthRepositoryProvider).getVitalsEntries();

  Future<void> add(VitalsEntry entry) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.addVitalsEntry(entry);
    state = await AsyncValue.guard(() => repo.getVitalsEntries());
  }

  Future<void> delete(String id) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.deleteVitalsEntry(id);
    state = await AsyncValue.guard(() => repo.getVitalsEntries());
  }
}

final vitalsControllerProvider =
    AsyncNotifierProvider<VitalsController, List<VitalsEntry>>(
      VitalsController.new,
    );

class ConditionsController extends AsyncNotifier<List<MedicalCondition>> {
  @override
  Future<List<MedicalCondition>> build() =>
      ref.watch(personalHealthRepositoryProvider).getConditions();

  Future<void> add(MedicalCondition condition) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.addCondition(condition);
    state = await AsyncValue.guard(() => repo.getConditions());
  }

  Future<void> delete(String id) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.deleteCondition(id);
    state = await AsyncValue.guard(() => repo.getConditions());
  }
}

final conditionsControllerProvider =
    AsyncNotifierProvider<ConditionsController, List<MedicalCondition>>(
      ConditionsController.new,
    );

class FamilyHistoryController
    extends AsyncNotifier<List<FamilyMedicalHistoryEntry>> {
  @override
  Future<List<FamilyMedicalHistoryEntry>> build() =>
      ref.watch(personalHealthRepositoryProvider).getFamilyHistory();

  Future<void> add(FamilyMedicalHistoryEntry entry) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.addFamilyHistory(entry);
    state = await AsyncValue.guard(() => repo.getFamilyHistory());
  }

  Future<void> delete(String id) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.deleteFamilyHistory(id);
    state = await AsyncValue.guard(() => repo.getFamilyHistory());
  }
}

final familyHistoryControllerProvider =
    AsyncNotifierProvider<
      FamilyHistoryController,
      List<FamilyMedicalHistoryEntry>
    >(FamilyHistoryController.new);

class AllergiesController extends AsyncNotifier<List<Allergy>> {
  @override
  Future<List<Allergy>> build() =>
      ref.watch(personalHealthRepositoryProvider).getAllergies();

  Future<void> add(Allergy allergy) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.addAllergy(allergy);
    state = await AsyncValue.guard(() => repo.getAllergies());
  }

  Future<void> delete(String id) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.deleteAllergy(id);
    state = await AsyncValue.guard(() => repo.getAllergies());
  }
}

final allergiesControllerProvider =
    AsyncNotifierProvider<AllergiesController, List<Allergy>>(
      AllergiesController.new,
    );

class HabitsController extends AsyncNotifier<List<Habit>> {
  @override
  Future<List<Habit>> build() =>
      ref.watch(personalHealthRepositoryProvider).getHabits();

  Future<void> add(Habit habit) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.addHabit(habit);
    state = await AsyncValue.guard(() => repo.getHabits());
  }

  Future<void> delete(String id) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    await repo.deleteHabit(id);
    state = await AsyncValue.guard(() => repo.getHabits());
  }
}

final habitsControllerProvider =
    AsyncNotifierProvider<HabitsController, List<Habit>>(HabitsController.new);

class MenstrualInfoController extends AsyncNotifier<MenstrualInfo?> {
  @override
  Future<MenstrualInfo?> build() =>
      ref.watch(personalHealthRepositoryProvider).getMenstrualInfo();

  Future<void> updateInfo(MenstrualInfo info) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    state = AsyncData(await repo.updateMenstrualInfo(info));
  }
}

final menstrualInfoControllerProvider =
    AsyncNotifierProvider<MenstrualInfoController, MenstrualInfo?>(
      MenstrualInfoController.new,
    );

class MedicalContactsController extends AsyncNotifier<MedicalContacts> {
  @override
  Future<MedicalContacts> build() =>
      ref.watch(personalHealthRepositoryProvider).getMedicalContacts();

  Future<void> updateContacts(MedicalContacts contacts) async {
    final repo = ref.read(personalHealthRepositoryProvider);
    state = AsyncData(await repo.updateMedicalContacts(contacts));
  }
}

final medicalContactsControllerProvider =
    AsyncNotifierProvider<MedicalContactsController, MedicalContacts>(
      MedicalContactsController.new,
    );
