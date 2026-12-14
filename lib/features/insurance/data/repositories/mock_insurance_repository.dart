import 'dart:math';

import '../../domain/insurance_models.dart';
import '../../domain/insurance_repository.dart';

/// [DEMO DATA] In-memory mock repository. Replace with a real backend-backed
/// implementation once the Spring Boot insurance service is available.
class MockInsuranceRepository implements InsuranceRepository {
  final List<InsurancePolicy> _policies = [
    InsurancePolicy(
      id: 'policy-1',
      planType: InsurancePlanType.familyFloater,
      providerName: 'Star Health Insurance',
      policyNumber: 'SH-FF-884210',
      sumInsured: 1000000,
      premiumAmount: 18500,
      startDate: DateTime.now().subtract(const Duration(days: 200)),
      expiryDate: DateTime.now().add(const Duration(days: 165)),
    ),
    InsurancePolicy(
      id: 'policy-2',
      planType: InsurancePlanType.personalAccident,
      providerName: 'ICICI Lombard',
      policyNumber: 'IL-PA-220934',
      sumInsured: 500000,
      premiumAmount: 2400,
      startDate: DateTime.now().subtract(const Duration(days: 340)),
      expiryDate: DateTime.now().add(const Duration(days: 25)),
    ),
    InsurancePolicy(
      id: 'policy-3',
      planType: InsurancePlanType.criticalIllness,
      providerName: 'HDFC Ergo',
      policyNumber: 'HE-CI-119872',
      sumInsured: 2000000,
      premiumAmount: 9800,
      startDate: DateTime.now().subtract(const Duration(days: 420)),
      expiryDate: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  final Map<String, List<InsuranceClaim>> _claims = {
    'policy-1': [
      InsuranceClaim(
        id: 'claim-1',
        policyId: 'policy-1',
        filedDate: DateTime.now().subtract(const Duration(days: 40)),
        description: 'Hospitalization for appendectomy',
        claimedAmount: 85000,
        status: ClaimStatus.settled,
      ),
    ],
  };

  final _random = Random();

  @override
  Future<List<InsurancePolicy>> getPolicies() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_policies);
  }

  @override
  Future<InsurancePolicy> addPolicy(InsurancePolicy policy) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final created = InsurancePolicy(
      id: 'policy-${_random.nextInt(1000000)}',
      planType: policy.planType,
      providerName: policy.providerName,
      policyNumber: policy.policyNumber,
      sumInsured: policy.sumInsured,
      premiumAmount: policy.premiumAmount,
      startDate: policy.startDate,
      expiryDate: policy.expiryDate,
      policyDocumentPath: policy.policyDocumentPath,
      familyMemberId: policy.familyMemberId,
    );
    _policies.add(created);
    return created;
  }

  @override
  Future<InsurancePolicy> updatePolicy(InsurancePolicy policy) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _policies.indexWhere((p) => p.id == policy.id);
    if (index == -1) {
      throw StateError('Policy ${policy.id} not found');
    }
    _policies[index] = policy;
    return policy;
  }

  @override
  Future<void> deletePolicy(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _policies.removeWhere((p) => p.id == id);
    _claims.remove(id);
  }

  @override
  Future<List<InsuranceClaim>> getClaims(String policyId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_claims[policyId] ?? const []);
  }

  @override
  Future<InsuranceClaim> fileClaim(InsuranceClaim claim) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final created = InsuranceClaim(
      id: 'claim-${_random.nextInt(1000000)}',
      policyId: claim.policyId,
      filedDate: claim.filedDate,
      description: claim.description,
      claimedAmount: claim.claimedAmount,
      status: claim.status,
    );
    _claims.putIfAbsent(claim.policyId, () => []).add(created);
    return created;
  }
}
