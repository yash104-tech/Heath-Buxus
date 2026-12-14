import '../../../../shared/models/health_profile.dart';
import '../../domain/preventive_care_models.dart';
import '../../domain/preventive_care_recommendation_engine.dart';
import '../../domain/preventive_care_repository.dart';

/// In-memory demo implementation. Seeds a plausible profile and tracks
/// mark-done state locally; nothing here is connected to a real backend.
class MockPreventiveCareRepository implements PreventiveCareRepository {
  PreventiveCareProfile _profile = const PreventiveCareProfile(
    age: 42,
    gender: Gender.male,
    profession: Profession.deskJob,
    habits: {LifestyleHabit.sedentary},
  );

  final Map<String, DateTime> _lastDoneOverrides = {
    'checkup_annual': DateTime.now().subtract(const Duration(days: 400)),
  };

  @override
  Future<PreventiveCareProfile> getProfile() async => _profile;

  @override
  Future<void> updateProfile(PreventiveCareProfile profile) async {
    _profile = profile;
  }

  @override
  Future<List<PreventiveRecommendation>> getRecommendations() async {
    final base = PreventiveCareRecommendationEngine.generate(_profile);
    return base.map((rec) {
      final lastDone = _lastDoneOverrides[rec.id];
      if (lastDone == null) return rec;
      return rec.copyWith(
        lastDoneOn: lastDone,
        nextDueOn: _estimateNextDue(rec, lastDone),
      );
    }).toList();
  }

  @override
  Future<void> markDone(String recommendationId) async {
    _lastDoneOverrides[recommendationId] = DateTime.now();
  }

  DateTime _estimateNextDue(PreventiveRecommendation rec, DateTime lastDone) {
    final freq = rec.recommendedFrequency.toLowerCase();
    if (freq.contains('12 month') || freq.contains('annual')) {
      return lastDone.add(const Duration(days: 365));
    }
    if (freq.contains('24 month') || freq.contains('2 year')) {
      return lastDone.add(const Duration(days: 730));
    }
    if (freq.contains('3 year')) {
      return lastDone.add(const Duration(days: 1095));
    }
    if (freq.contains('10 year')) {
      return lastDone.add(const Duration(days: 3650));
    }
    return lastDone.add(const Duration(days: 365));
  }
}
