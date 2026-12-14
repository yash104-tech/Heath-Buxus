import '../../../shared/models/health_profile.dart';
import 'preventive_care_models.dart';

/// Generates general, educational screening/lifestyle/vaccination
/// suggestions from age, gender, profession and self-reported habits.
///
/// This is deliberately simple, static reference logic — not a clinical
/// decision engine and not backed by AI. Output must always be presented
/// as general guidance, never personalized clinical advice.
abstract final class PreventiveCareRecommendationEngine {
  static List<PreventiveRecommendation> generate(
    PreventiveCareProfile profile,
  ) {
    final age = profile.age ?? 30;
    final recs = <PreventiveRecommendation>[];

    recs.add(
      const PreventiveRecommendation(
        id: 'checkup_annual',
        category: RecommendationCategory.routineCheckup,
        title: 'Annual general health checkup',
        reason: 'Recommended for all adults regardless of age or history.',
        recommendedFrequency: 'Every 12 months',
      ),
    );

    if (age >= 30) {
      recs.add(
        const PreventiveRecommendation(
          id: 'bp_check',
          category: RecommendationCategory.screening,
          title: 'Blood pressure check',
          reason: 'Age 30+, general cardiovascular screening.',
          recommendedFrequency: 'Every 12 months',
        ),
      );
    }

    if (age >= 35) {
      recs.add(
        const PreventiveRecommendation(
          id: 'lipid_profile',
          category: RecommendationCategory.screening,
          title: 'Lipid profile (cholesterol)',
          reason: 'Age 35+, general cardiovascular risk screening.',
          recommendedFrequency: 'Every 12-24 months',
        ),
      );
    }

    if (age >= 45) {
      recs.add(
        const PreventiveRecommendation(
          id: 'diabetes_screen',
          category: RecommendationCategory.screening,
          title: 'Blood glucose / diabetes screening',
          reason: 'Age 45+, general metabolic screening.',
          recommendedFrequency: 'Every 12 months',
        ),
      );
    }

    if (profile.gender == Gender.female && age >= 21) {
      recs.add(
        const PreventiveRecommendation(
          id: 'cervical_screen',
          category: RecommendationCategory.screening,
          title: 'Cervical cancer screening (Pap smear)',
          reason: 'General guideline for adult women, age 21+.',
          recommendedFrequency: 'Every 3 years',
        ),
      );
    }

    if (profile.gender == Gender.female && age >= 40) {
      recs.add(
        const PreventiveRecommendation(
          id: 'mammogram',
          category: RecommendationCategory.screening,
          title: 'Mammogram (breast cancer screening)',
          reason: 'General guideline for women, age 40+.',
          recommendedFrequency: 'Every 1-2 years',
        ),
      );
    }

    if (profile.gender == Gender.male && age >= 50) {
      recs.add(
        const PreventiveRecommendation(
          id: 'prostate_screen',
          category: RecommendationCategory.screening,
          title: 'Prostate health check',
          reason: 'General guideline for men, age 50+.',
          recommendedFrequency: 'Every 12 months',
        ),
      );
    }

    if (age >= 45) {
      recs.add(
        const PreventiveRecommendation(
          id: 'colon_screen',
          category: RecommendationCategory.screening,
          title: 'Colorectal cancer screening',
          reason: 'General guideline for adults, age 45+.',
          recommendedFrequency: 'Every 1-10 years depending on method',
        ),
      );
    }

    recs.add(
      const PreventiveRecommendation(
        id: 'flu_shot',
        category: RecommendationCategory.vaccination,
        title: 'Seasonal flu vaccination',
        reason: 'Recommended annually for most adults.',
        recommendedFrequency: 'Every 12 months',
      ),
    );

    if (age >= 50) {
      recs.add(
        const PreventiveRecommendation(
          id: 'shingles_vaccine',
          category: RecommendationCategory.vaccination,
          title: 'Shingles vaccination',
          reason: 'General guideline for adults, age 50+.',
          recommendedFrequency: 'One-time / per guideline',
        ),
      );
    }

    switch (profile.profession) {
      case Profession.fieldOrManualLabor:
        recs.add(
          const PreventiveRecommendation(
            id: 'tetanus_booster',
            category: RecommendationCategory.vaccination,
            title: 'Tetanus booster',
            reason: 'Manual/field work carries higher injury exposure.',
            recommendedFrequency: 'Every 10 years',
          ),
        );
        recs.add(
          const PreventiveRecommendation(
            id: 'musculoskeletal_check',
            category: RecommendationCategory.screening,
            title: 'Musculoskeletal / joint checkup',
            reason: 'Physically demanding work increases strain-related risk.',
            recommendedFrequency: 'Every 12 months',
          ),
        );
        break;
      case Profession.healthcareWorker:
        recs.add(
          const PreventiveRecommendation(
            id: 'hepb_vaccine',
            category: RecommendationCategory.vaccination,
            title: 'Hepatitis B vaccination status check',
            reason: 'Occupational exposure risk for healthcare workers.',
            recommendedFrequency: 'Verify status / per guideline',
          ),
        );
        break;
      case Profession.driverOrTransport:
        recs.add(
          const PreventiveRecommendation(
            id: 'vision_hearing_driver',
            category: RecommendationCategory.screening,
            title: 'Vision and hearing check',
            reason:
                'Driving occupations benefit from regular sensory screening.',
            recommendedFrequency: 'Every 12 months',
          ),
        );
        break;
      case Profession.deskJob:
        recs.add(
          const PreventiveRecommendation(
            id: 'posture_eye_strain',
            category: RecommendationCategory.lifestyle,
            title: 'Eye strain & posture review',
            reason: 'Prolonged desk work increases risk of eye strain and back/neck issues.',
            recommendedFrequency: 'Ongoing / annual check-in',
          ),
        );
        break;
      case Profession.other:
        break;
    }

    if (profile.habits.contains(LifestyleHabit.smoking)) {
      recs.add(
        const PreventiveRecommendation(
          id: 'lung_health',
          category: RecommendationCategory.lifestyle,
          title: 'Lung health discussion with a doctor',
          reason: 'Self-reported smoking habit.',
          recommendedFrequency: 'At next checkup',
        ),
      );
    }

    if (profile.habits.contains(LifestyleHabit.alcohol)) {
      recs.add(
        const PreventiveRecommendation(
          id: 'liver_function',
          category: RecommendationCategory.screening,
          title: 'Liver function test',
          reason: 'Self-reported regular alcohol use.',
          recommendedFrequency: 'Every 12 months',
        ),
      );
    }

    if (profile.habits.contains(LifestyleHabit.sedentary)) {
      recs.add(
        const PreventiveRecommendation(
          id: 'activity_nudge',
          category: RecommendationCategory.lifestyle,
          title: 'Increase daily physical activity',
          reason: 'Self-reported mostly sedentary lifestyle.',
          recommendedFrequency: 'Ongoing',
        ),
      );
    }

    if (profile.habits.contains(LifestyleHabit.highStress)) {
      recs.add(
        const PreventiveRecommendation(
          id: 'mental_wellbeing_checkin',
          category: RecommendationCategory.lifestyle,
          title: 'Mental wellbeing check-in',
          reason: 'Self-reported high stress levels.',
          recommendedFrequency: 'Ongoing',
        ),
      );
    }

    return recs;
  }
}
