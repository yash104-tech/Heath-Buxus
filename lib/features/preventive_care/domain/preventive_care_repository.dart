import 'preventive_care_models.dart';

/// Source of the user's recommendations and their tracked completion state.
abstract class PreventiveCareRepository {
  Future<PreventiveCareProfile> getProfile();
  Future<void> updateProfile(PreventiveCareProfile profile);

  /// Recommendations for the current profile, merged with any tracked
  /// completion/next-due state the user has recorded.
  Future<List<PreventiveRecommendation>> getRecommendations();

  /// Marks a recommendation done today and computes its next-due date
  /// from [PreventiveRecommendation.recommendedFrequency] heuristically.
  Future<void> markDone(String recommendationId);
}
