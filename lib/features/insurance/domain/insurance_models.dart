/// Real plan types per Health Buxus Information Design §Insurance.
enum InsurancePlanType {
  individualHealth,
  familyFloater,
  seniorCitizen,
  criticalIllness,
  personalAccident,
  maternity,
  topUp,
  groupHealth,
  travel,
  lifeTerm,
}

extension InsurancePlanTypeX on InsurancePlanType {
  String get label {
    switch (this) {
      case InsurancePlanType.individualHealth:
        return 'Individual Health';
      case InsurancePlanType.familyFloater:
        return 'Family Floater';
      case InsurancePlanType.seniorCitizen:
        return 'Senior Citizen';
      case InsurancePlanType.criticalIllness:
        return 'Critical Illness';
      case InsurancePlanType.personalAccident:
        return 'Personal Accident';
      case InsurancePlanType.maternity:
        return 'Maternity';
      case InsurancePlanType.topUp:
        return 'Top-up';
      case InsurancePlanType.groupHealth:
        return 'Group Health';
      case InsurancePlanType.travel:
        return 'Travel';
      case InsurancePlanType.lifeTerm:
        return 'Life Term';
    }
  }

  String get suitableFor {
    switch (this) {
      case InsurancePlanType.individualHealth:
        return 'Suitable for a single adult wanting standalone hospitalization cover.';
      case InsurancePlanType.familyFloater:
        return 'Suitable for families sharing one sum insured across all members.';
      case InsurancePlanType.seniorCitizen:
        return 'Suitable for parents or members above 60 needing age-specific cover.';
      case InsurancePlanType.criticalIllness:
        return 'Suitable for lump-sum payout on diagnosis of specified serious illnesses.';
      case InsurancePlanType.personalAccident:
        return 'Suitable for cover against accidental injury, disability or death.';
      case InsurancePlanType.maternity:
        return 'Suitable for planned pregnancy and newborn care costs.';
      case InsurancePlanType.topUp:
        return 'Suitable for extending an existing base policy\'s sum insured affordably.';
      case InsurancePlanType.groupHealth:
        return 'Suitable for employer-provided cover for employees and dependents.';
      case InsurancePlanType.travel:
        return 'Suitable for medical emergencies and trip-related cover while traveling.';
      case InsurancePlanType.lifeTerm:
        return 'Suitable for pure life cover with a payout to nominees on death.';
    }
  }
}

enum ClaimStatus { submitted, underReview, approved, rejected, settled }

extension ClaimStatusX on ClaimStatus {
  String get label {
    switch (this) {
      case ClaimStatus.submitted:
        return 'Submitted';
      case ClaimStatus.underReview:
        return 'Under review';
      case ClaimStatus.approved:
        return 'Approved';
      case ClaimStatus.rejected:
        return 'Rejected';
      case ClaimStatus.settled:
        return 'Settled';
    }
  }
}

class InsuranceClaim {
  const InsuranceClaim({
    required this.id,
    required this.policyId,
    required this.filedDate,
    required this.description,
    required this.claimedAmount,
    required this.status,
  });

  final String id;
  final String policyId;
  final DateTime filedDate;
  final String description;
  final double claimedAmount;
  final ClaimStatus status;

  InsuranceClaim copyWith({ClaimStatus? status}) {
    return InsuranceClaim(
      id: id,
      policyId: policyId,
      filedDate: filedDate,
      description: description,
      claimedAmount: claimedAmount,
      status: status ?? this.status,
    );
  }
}

class InsurancePolicy {
  const InsurancePolicy({
    required this.id,
    required this.planType,
    required this.providerName,
    required this.policyNumber,
    required this.sumInsured,
    required this.premiumAmount,
    required this.startDate,
    required this.expiryDate,
    this.policyDocumentPath,
    this.familyMemberId,
  });

  final String id;
  final InsurancePlanType planType;
  final String providerName;
  final String policyNumber;
  final double sumInsured;
  final double premiumAmount;
  final DateTime startDate;
  final DateTime expiryDate;
  final String? policyDocumentPath;
  final String? familyMemberId;

  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  bool get isExpired => daysUntilExpiry < 0;

  InsurancePolicy copyWith({
    InsurancePlanType? planType,
    String? providerName,
    String? policyNumber,
    double? sumInsured,
    double? premiumAmount,
    DateTime? startDate,
    DateTime? expiryDate,
    String? policyDocumentPath,
    String? familyMemberId,
  }) {
    return InsurancePolicy(
      id: id,
      planType: planType ?? this.planType,
      providerName: providerName ?? this.providerName,
      policyNumber: policyNumber ?? this.policyNumber,
      sumInsured: sumInsured ?? this.sumInsured,
      premiumAmount: premiumAmount ?? this.premiumAmount,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      policyDocumentPath: policyDocumentPath ?? this.policyDocumentPath,
      familyMemberId: familyMemberId ?? this.familyMemberId,
    );
  }
}
