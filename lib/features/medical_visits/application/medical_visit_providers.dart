import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_medical_visit_repository.dart';
import '../domain/medical_visit_repository.dart';
import '../domain/visit_models.dart';

/// Swap for a real Dio-backed repository once the backend exists.
final medicalVisitRepositoryProvider = Provider<MedicalVisitRepository>((ref) {
  return MockMedicalVisitRepository();
});

final medicalVisitListProvider =
    AsyncNotifierProvider<MedicalVisitListController, List<MedicalVisit>>(
      MedicalVisitListController.new,
    );

class MedicalVisitListController extends AsyncNotifier<List<MedicalVisit>> {
  @override
  Future<List<MedicalVisit>> build() {
    return ref.watch(medicalVisitRepositoryProvider).getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(medicalVisitRepositoryProvider).getAll(),
    );
  }

  Future<void> createVisit(MedicalVisit visit) async {
    await ref.read(medicalVisitRepositoryProvider).create(visit);
    await refresh();
  }

  Future<void> updateVisit(MedicalVisit visit) async {
    await ref.read(medicalVisitRepositoryProvider).update(visit);
    await refresh();
  }

  Future<void> deleteVisit(String id) async {
    await ref.read(medicalVisitRepositoryProvider).delete(id);
    await refresh();
  }
}
