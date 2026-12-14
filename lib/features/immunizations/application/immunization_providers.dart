import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_immunization_repository.dart';
import '../domain/immunization_models.dart';
import '../domain/immunization_repository.dart';

final immunizationRepositoryProvider = Provider<ImmunizationRepository>((ref) {
  return MockImmunizationRepository();
});

final immunizationsProvider =
    FutureProvider.autoDispose<List<ImmunizationRecord>>((ref) async {
      final repo = ref.watch(immunizationRepositoryProvider);
      return repo.getAll();
    });

class ImmunizationController extends Notifier<void> {
  @override
  void build() {}

  Future<void> add(ImmunizationRecord record) async {
    await ref.read(immunizationRepositoryProvider).add(record);
    ref.invalidate(immunizationsProvider);
  }

  Future<void> update(ImmunizationRecord record) async {
    await ref.read(immunizationRepositoryProvider).update(record);
    ref.invalidate(immunizationsProvider);
  }

  Future<void> delete(String id) async {
    await ref.read(immunizationRepositoryProvider).delete(id);
    ref.invalidate(immunizationsProvider);
  }
}

final immunizationControllerProvider =
    NotifierProvider<ImmunizationController, void>(ImmunizationController.new);
