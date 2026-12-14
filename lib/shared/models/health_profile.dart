/// Core personal-details profile, per Information Design §2.1.
/// Shared by Onboarding (collects it), My Health (displays/edits it),
/// Dashboard (greeting), and Family Health (one per family member).
class HealthProfile {
  const HealthProfile({
    required this.userId,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.dateOfBirth,
    required this.mobileNo,
    this.emergencyContact,
    this.email,
    this.gender,
    this.maritalStatus,
    this.childrenCount = 0,
    this.address,
    this.bloodGroup,
    this.heightCm,
    this.weightKg,
  });

  final String userId;
  final String firstName;
  final String? middleName;
  final String lastName;
  final DateTime? dateOfBirth;
  final String mobileNo;
  final String? emergencyContact;
  final String? email;
  final Gender? gender;
  final MaritalStatus? maritalStatus;
  final int childrenCount;
  final String? address;
  final BloodGroup? bloodGroup;
  final double? heightCm;
  final double? weightKg;

  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    var years = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      years--;
    }
    return years;
  }

  /// BMI = kg / m^2, null if height or weight is missing.
  double? get bmi {
    if (heightCm == null || weightKg == null || heightCm == 0) return null;
    final heightM = heightCm! / 100;
    return weightKg! / (heightM * heightM);
  }

  String get fullName => [
    firstName,
    middleName,
    lastName,
  ].where((p) => p != null && p.isNotEmpty).join(' ');

  HealthProfile copyWith({
    String? firstName,
    String? middleName,
    String? lastName,
    DateTime? dateOfBirth,
    String? mobileNo,
    String? emergencyContact,
    String? email,
    Gender? gender,
    MaritalStatus? maritalStatus,
    int? childrenCount,
    String? address,
    BloodGroup? bloodGroup,
    double? heightCm,
    double? weightKg,
  }) {
    return HealthProfile(
      userId: userId,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      mobileNo: mobileNo ?? this.mobileNo,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      childrenCount: childrenCount ?? this.childrenCount,
      address: address ?? this.address,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
    );
  }
}

enum Gender { male, female }

enum MaritalStatus { married, unmarried }

enum BloodGroup { aPos, aNeg, bPos, bNeg, oPos, oNeg, abPos, abNeg }

extension BloodGroupLabel on BloodGroup {
  String get label => switch (this) {
    BloodGroup.aPos => 'A+',
    BloodGroup.aNeg => 'A-',
    BloodGroup.bPos => 'B+',
    BloodGroup.bNeg => 'B-',
    BloodGroup.oPos => 'O+',
    BloodGroup.oNeg => 'O-',
    BloodGroup.abPos => 'AB+',
    BloodGroup.abNeg => 'AB-',
  };
}
