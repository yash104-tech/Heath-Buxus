/// "Conditions" per Information Design §2.3: known conditions, family
/// history, allergies, lifestyle habits, and (where applicable)
/// menstrual/menopause tracking.

class MedicalCondition {
  const MedicalCondition({
    required this.id,
    required this.name,
    this.documentRef,
  });
  final String id;
  final String name;
  final String? documentRef;
}

class FamilyMedicalHistoryEntry {
  const FamilyMedicalHistoryEntry({
    required this.id,
    required this.condition,
    required this.relationship,
  });
  final String id;
  final String condition;
  final String relationship;
}

enum AllergenType { food, drugs, environmental, fabrics }

enum AllergySeverity { mild, moderate, severe }

extension AllergenTypeLabel on AllergenType {
  String get label => switch (this) {
    AllergenType.food => 'Food',
    AllergenType.drugs => 'Drugs',
    AllergenType.environmental => 'Environmental',
    AllergenType.fabrics => 'Fabrics',
  };
}

extension AllergySeverityLabel on AllergySeverity {
  String get label => switch (this) {
    AllergySeverity.mild => 'Mild',
    AllergySeverity.moderate => 'Moderate',
    AllergySeverity.severe => 'Severe',
  };
}

class Allergy {
  const Allergy({
    required this.id,
    required this.allergen,
    required this.type,
    required this.severity,
    this.symptoms,
    this.observedSince,
  });
  final String id;
  final String allergen;
  final AllergenType type;
  final AllergySeverity severity;
  final String? symptoms;

  /// Free-text duration, e.g. "3 years" — matches the doc's "years, months".
  final String? observedSince;
}

enum HabitType { smoking, alcohol, tobacco, gutka }

extension HabitTypeLabel on HabitType {
  String get label => switch (this) {
    HabitType.smoking => 'Smoking',
    HabitType.alcohol => 'Alcohol',
    HabitType.tobacco => 'Tobacco',
    HabitType.gutka => 'Gutka',
  };

  String get quantityUnit => switch (this) {
    HabitType.smoking => 'cigarettes/day',
    HabitType.alcohol => 'ml/day',
    HabitType.tobacco => 'gm/day',
    HabitType.gutka => 'gm/day',
  };
}

class Habit {
  const Habit({
    required this.id,
    required this.type,
    required this.quantityPerDay,
    this.sinceDescription,
  });
  final String id;
  final HabitType type;
  final double quantityPerDay;

  /// Free-text duration, e.g. "5 years".
  final String? sinceDescription;
}

/// Only relevant for some profiles; shown conditionally by the UI.
class MenstrualInfo {
  const MenstrualInfo({
    this.periodsRegular,
    this.menopause,
    this.menopauseAge,
    this.lastMenstrualPeriod,
  });

  final bool? periodsRegular;
  final bool? menopause;
  final int? menopauseAge;
  final DateTime? lastMenstrualPeriod;

  MenstrualInfo copyWith({
    bool? periodsRegular,
    bool? menopause,
    int? menopauseAge,
    DateTime? lastMenstrualPeriod,
  }) {
    return MenstrualInfo(
      periodsRegular: periodsRegular ?? this.periodsRegular,
      menopause: menopause ?? this.menopause,
      menopauseAge: menopauseAge ?? this.menopauseAge,
      lastMenstrualPeriod: lastMenstrualPeriod ?? this.lastMenstrualPeriod,
    );
  }
}
