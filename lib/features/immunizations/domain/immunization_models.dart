/// Per Information Design §2.5.
enum CovidVaccine {
  covaxin,
  covishield,
  corbevax,
  johnsonAndJohnson,
  moderna,
  novavax,
  sputnikLight,
  sputnikV,
  zydusCadila,
}

extension CovidVaccineLabel on CovidVaccine {
  String get label => switch (this) {
    CovidVaccine.covaxin => 'Covaxin',
    CovidVaccine.covishield => 'Covishield',
    CovidVaccine.corbevax => 'Corbevax',
    CovidVaccine.johnsonAndJohnson => 'Johnson & Johnson',
    CovidVaccine.moderna => 'Moderna',
    CovidVaccine.novavax => 'Novavax',
    CovidVaccine.sputnikLight => 'Sputnik Light',
    CovidVaccine.sputnikV => 'Sputnik V',
    CovidVaccine.zydusCadila => 'Zydus Cadila',
  };
}

enum VaccineCategory { covid19, kids, other }

class ImmunizationRecord {
  const ImmunizationRecord({
    required this.id,
    required this.category,
    required this.vaccineName,
    required this.doseLabel,
    required this.administered,
    this.administrationDate,
    this.nextDoseDate,
    this.provider,
    this.certificateImagePath,
    this.reminderEnabled = false,
    this.familyMemberId,
  });

  final String id;
  final VaccineCategory category;

  /// For COVID-19, a [CovidVaccine.label]; for kids/other, free text.
  final String vaccineName;

  /// e.g. "1st Dose", "2nd Dose", "Precautionary Dose", or a free label
  /// for non-COVID vaccines.
  final String doseLabel;
  final bool administered;
  final DateTime? administrationDate;
  final DateTime? nextDoseDate;
  final String? provider;
  final String? certificateImagePath;
  final bool reminderEnabled;

  /// userId from shared/models/family_member.dart, or null for the
  /// current (Primary) user themself.
  final String? familyMemberId;

  ImmunizationRecord copyWith({
    VaccineCategory? category,
    String? vaccineName,
    String? doseLabel,
    bool? administered,
    DateTime? administrationDate,
    DateTime? nextDoseDate,
    String? provider,
    String? certificateImagePath,
    bool? reminderEnabled,
  }) {
    return ImmunizationRecord(
      id: id,
      category: category ?? this.category,
      vaccineName: vaccineName ?? this.vaccineName,
      doseLabel: doseLabel ?? this.doseLabel,
      administered: administered ?? this.administered,
      administrationDate: administrationDate ?? this.administrationDate,
      nextDoseDate: nextDoseDate ?? this.nextDoseDate,
      provider: provider ?? this.provider,
      certificateImagePath: certificateImagePath ?? this.certificateImagePath,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      familyMemberId: familyMemberId,
    );
  }
}
