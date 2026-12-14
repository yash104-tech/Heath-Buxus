import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_medical_records_repository.dart';
import '../domain/medical_record_models.dart';
import '../domain/medical_records_repository.dart';

final medicalRecordsRepositoryProvider = Provider<MedicalRecordsRepository>((
  ref,
) {
  return MockMedicalRecordsRepository();
});

class MedicalRecordsController extends AsyncNotifier<List<MedicalRecord>> {
  @override
  Future<List<MedicalRecord>> build() =>
      ref.watch(medicalRecordsRepositoryProvider).getRecords();

  Future<void> refresh() async {
    final repo = ref.read(medicalRecordsRepositoryProvider);
    state = await AsyncValue.guard(() => repo.getRecords());
  }

  Future<void> add(MedicalRecord record) async {
    final repo = ref.read(medicalRecordsRepositoryProvider);
    await repo.addRecord(record);
    state = await AsyncValue.guard(() => repo.getRecords());
  }

  Future<void> updateRecord(MedicalRecord record) async {
    final repo = ref.read(medicalRecordsRepositoryProvider);
    await repo.updateRecord(record);
    state = await AsyncValue.guard(() => repo.getRecords());
  }

  Future<void> delete(String id) async {
    final repo = ref.read(medicalRecordsRepositoryProvider);
    await repo.deleteRecord(id);
    state = await AsyncValue.guard(() => repo.getRecords());
  }

  Future<void> requestOcr(String id) async {
    final repo = ref.read(medicalRecordsRepositoryProvider);
    await repo.requestOcr(id);
    state = await AsyncValue.guard(() => repo.getRecords());
  }
}

final medicalRecordsControllerProvider =
    AsyncNotifierProvider<MedicalRecordsController, List<MedicalRecord>>(
      MedicalRecordsController.new,
    );

/// Free-text search query for the records list.
final recordsSearchQueryProvider = StateProvider<String>((ref) => '');

/// Optional type filter; null means "all types".
final recordsTypeFilterProvider = StateProvider<MedicalRecordType?>(
  (ref) => null,
);

/// Derived, filtered list the list screen actually renders.
final filteredMedicalRecordsProvider =
    Provider<AsyncValue<List<MedicalRecord>>>((ref) {
      final records = ref.watch(medicalRecordsControllerProvider);
      final query = ref.watch(recordsSearchQueryProvider).trim().toLowerCase();
      final typeFilter = ref.watch(recordsTypeFilterProvider);

      return records.whenData((list) {
        return list.where((r) {
          final matchesType = typeFilter == null || r.type == typeFilter;
          final matchesQuery =
              query.isEmpty ||
              r.title.toLowerCase().contains(query) ||
              r.tags.any((t) => t.toLowerCase().contains(query));
          return matchesType && matchesQuery;
        }).toList()..sort((a, b) => b.recordDate.compareTo(a.recordDate));
      });
    });
