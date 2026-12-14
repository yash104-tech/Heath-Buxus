import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_preventive_care_repository.dart';
import '../domain/preventive_care_repository.dart';
import '../domain/preventive_care_models.dart';

final preventiveCareRepositoryProvider = Provider<PreventiveCareRepository>((
  ref,
) {
  return MockPreventiveCareRepository();
});

final preventiveCareProfileProvider = FutureProvider<PreventiveCareProfile>((
  ref,
) {
  return ref.watch(preventiveCareRepositoryProvider).getProfile();
});

final preventiveRecommendationsProvider =
    FutureProvider<List<PreventiveRecommendation>>((ref) {
      return ref.watch(preventiveCareRepositoryProvider).getRecommendations();
    });

class PreventiveCareController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> markDone(String recommendationId) async {
    await ref.read(preventiveCareRepositoryProvider).markDone(recommendationId);
    ref.invalidate(preventiveRecommendationsProvider);
  }

  Future<void> updateProfile(PreventiveCareProfile profile) async {
    await ref.read(preventiveCareRepositoryProvider).updateProfile(profile);
    ref.invalidate(preventiveRecommendationsProvider);
    ref.invalidate(preventiveCareProfileProvider);
  }
}

final preventiveCareControllerProvider =
    AsyncNotifierProvider<PreventiveCareController, void>(
      PreventiveCareController.new,
    );
