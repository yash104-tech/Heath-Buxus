/// Representative subset of the ~150-entry specialty taxonomy in
/// Information Design §2.4. Swap in the full list later without
/// changing any screen — they all read from here.
abstract final class SpecialtyCatalog {
  static const List<String> common = [
    'General Medicine',
    'Family Medicine',
    'Cardiology',
    'Dermatology',
    'Pediatrics',
    'Orthopedic Surgery',
    'Gynecology',
    'Otolaryngology (ENT)',
    'Ophthalmology',
    'Psychiatry',
    'Neurology',
    'Endocrinology',
    'Gastroenterology',
    'Urology',
    'Oncology',
    'Pulmonology',
    'Nephrology',
    'Rheumatology',
    'Dentistry',
    'General Surgery',
  ];
}

class DoctorContact {
  const DoctorContact({
    required this.id,
    required this.name,
    required this.specialty,
    this.contactNo,
  });
  final String id;
  final String name;
  final String specialty;
  final String? contactNo;
}

class MedicalContacts {
  const MedicalContacts({
    this.familyDoctorName,
    this.familyDoctorContact,
    this.preferredHospitalName,
    this.preferredHospitalAddress,
    this.preferredDoctors = const [],
  });

  final String? familyDoctorName;
  final String? familyDoctorContact;
  final String? preferredHospitalName;
  final String? preferredHospitalAddress;
  final List<DoctorContact> preferredDoctors;

  MedicalContacts copyWith({
    String? familyDoctorName,
    String? familyDoctorContact,
    String? preferredHospitalName,
    String? preferredHospitalAddress,
    List<DoctorContact>? preferredDoctors,
  }) {
    return MedicalContacts(
      familyDoctorName: familyDoctorName ?? this.familyDoctorName,
      familyDoctorContact: familyDoctorContact ?? this.familyDoctorContact,
      preferredHospitalName:
          preferredHospitalName ?? this.preferredHospitalName,
      preferredHospitalAddress:
          preferredHospitalAddress ?? this.preferredHospitalAddress,
      preferredDoctors: preferredDoctors ?? this.preferredDoctors,
    );
  }
}
