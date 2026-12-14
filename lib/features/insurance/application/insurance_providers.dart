import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_insurance_repository.dart';
import '../domain/insurance_models.dart';
import '../domain/insurance_repository.dart';

final insuranceRepositoryProvider = Provider<InsuranceRepository>((ref) {
  return MockInsuranceRepository();
});

final insurancePoliciesProvider =
    FutureProvider.autoDispose<List<InsurancePolicy>>((ref) async {
      final repo = ref.watch(insuranceRepositoryProvider);
      return repo.getPolicies();
    });

final policyClaimsProvider = FutureProvider.autoDispose
    .family<List<InsuranceClaim>, String>((ref, policyId) async {
      final repo = ref.watch(insuranceRepositoryProvider);
      return repo.getClaims(policyId);
    });

class InsuranceController extends Notifier<void> {
  @override
  void build() {}

  Future<void> addPolicy(InsurancePolicy policy) async {
    await ref.read(insuranceRepositoryProvider).addPolicy(policy);
    ref.invalidate(insurancePoliciesProvider);
  }

  Future<void> updatePolicy(InsurancePolicy policy) async {
    await ref.read(insuranceRepositoryProvider).updatePolicy(policy);
    ref.invalidate(insurancePoliciesProvider);
  }

  Future<void> deletePolicy(String id) async {
    await ref.read(insuranceRepositoryProvider).deletePolicy(id);
    ref.invalidate(insurancePoliciesProvider);
  }

  Future<void> fileClaim(InsuranceClaim claim) async {
    await ref.read(insuranceRepositoryProvider).fileClaim(claim);
    ref.invalidate(policyClaimsProvider(claim.policyId));
  }
}

final insuranceControllerProvider = NotifierProvider<InsuranceController, void>(
  InsuranceController.new,
);
