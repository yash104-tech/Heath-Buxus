import 'insurance_models.dart';

abstract interface class InsuranceRepository {
  Future<List<InsurancePolicy>> getPolicies();

  Future<InsurancePolicy> addPolicy(InsurancePolicy policy);

  Future<InsurancePolicy> updatePolicy(InsurancePolicy policy);

  Future<void> deletePolicy(String id);

  Future<List<InsuranceClaim>> getClaims(String policyId);

  Future<InsuranceClaim> fileClaim(InsuranceClaim claim);
}
