import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/health_profile.dart';

/// [DEMO DATA] Holds the signed-in user's profile in memory. Replace with
/// a repository backed by the local encrypted database + cloud sync once
/// those exist; every module that reads "the current user" should read
/// this provider rather than holding its own copy.
final currentProfileProvider = StateProvider<HealthProfile>((ref) {
  return HealthProfile(
    userId: 'demo-user-1',
    firstName: 'Aditya',
    lastName: 'Narayan',
    mobileNo: '+91 98765 43210',
    dateOfBirth: DateTime(1990, 4, 12),
    gender: Gender.male,
    bloodGroup: BloodGroup.oPos,
    heightCm: 175,
    weightKg: 72,
  );
});

/// Whether the current user has completed onboarding's progressive
/// profile + consent collection. Gates the sign-in → onboarding → home
/// redirect in the router.
final onboardingCompleteProvider = StateProvider<bool>((ref) => false);
