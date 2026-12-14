import '../../../shared/models/health_profile.dart';

/// Broad profession categories used to tailor screening suggestions.
/// This is local to Preventive Care for this pass — it is not yet part
/// of the shared [HealthProfile], since profession capture elsewhere
/// (e.g. onboarding) is out of scope here.
enum Profession {
  deskJob,
  fieldOrManualLabor,
  healthcareWorker,
  driverOrTransport,
  other,
}

extension ProfessionLabel on Profession {
  String get label => switch (this) {
    Profession.deskJob => 'Desk / office job',
    Profession.fieldOrManualLabor => 'Field or manual labor',
    Profession.healthcareWorker => 'Healthcare worker',
    Profession.driverOrTransport => 'Driver / transport',
    Profession.other => 'Other',
  };
}

enum LifestyleHabit { smoking, alcohol, sedentary, highStress }

extension LifestyleHabitLabel on LifestyleHabit {
  String get label => switch (this) {
    LifestyleHabit.smoking => 'Smoking',
    LifestyleHabit.alcohol => 'Regular alcohol use',
    LifestyleHabit.sedentary => 'Mostly sedentary',
    LifestyleHabit.highStress => 'High stress',
  };
}

/// The subset of profile/lifestyle inputs the recommendation engine
/// reasons over. Kept separate from [HealthProfile] so this module does
/// not need write access to shared models in this pass.
class PreventiveCareProfile {
  const PreventiveCareProfile({
    required this.age,
    required this.gender,
    required this.profession,
    required this.habits,
  });

  final int? age;
  final Gender? gender;
  final Profession profession;
  final Set<LifestyleHabit> habits;

  PreventiveCareProfile copyWith({
    int? age,
    Gender? gender,
    Profession? profession,
    Set<LifestyleHabit>? habits,
  }) {
    return PreventiveCareProfile(
      age: age ?? this.age,
      gender: gender ?? this.gender,
      profession: profession ?? this.profession,
      habits: habits ?? this.habits,
    );
  }
}

enum RecommendationCategory {
  screening,
  vaccination,
  lifestyle,
  routineCheckup,
}

extension RecommendationCategoryLabel on RecommendationCategory {
  String get label => switch (this) {
    RecommendationCategory.screening => 'Screening',
    RecommendationCategory.vaccination => 'Vaccination',
    RecommendationCategory.lifestyle => 'Lifestyle',
    RecommendationCategory.routineCheckup => 'Routine Checkup',
  };
}

/// A single generated recommendation, with user-tracked completion state.
class PreventiveRecommendation {
  const PreventiveRecommendation({
    required this.id,
    required this.category,
    required this.title,
    required this.reason,
    required this.recommendedFrequency,
    this.lastDoneOn,
    this.nextDueOn,
  });

  final String id;
  final RecommendationCategory category;
  final String title;

  /// Why this was suggested (e.g. "Age 40+, general cardiovascular screening").
  final String reason;

  /// Human-readable cadence, e.g. "Every 12 months".
  final String recommendedFrequency;
  final DateTime? lastDoneOn;
  final DateTime? nextDueOn;

  bool get isOverdue =>
      nextDueOn != null && nextDueOn!.isBefore(DateTime.now());

  PreventiveRecommendation copyWith({
    DateTime? lastDoneOn,
    DateTime? nextDueOn,
  }) {
    return PreventiveRecommendation(
      id: id,
      category: category,
      title: title,
      reason: reason,
      recommendedFrequency: recommendedFrequency,
      lastDoneOn: lastDoneOn ?? this.lastDoneOn,
      nextDueOn: nextDueOn ?? this.nextDueOn,
    );
  }
}
