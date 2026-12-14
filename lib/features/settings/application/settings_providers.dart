import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/settings_models.dart';

enum AppLanguage { english, hindi, kannada }

extension AppLanguageLabel on AppLanguage {
  String get label => switch (this) {
    AppLanguage.english => 'English',
    AppLanguage.hindi => 'Hindi',
    AppLanguage.kannada => 'Kannada',
  };
}

/// Demo-only: picking a language here does not actually localize any UI
/// text in this build.
final languageProvider = StateProvider<AppLanguage>(
  (ref) => AppLanguage.english,
);

final privacyPreferencesProvider = StateProvider<PrivacyPreferences>(
  (ref) => const PrivacyPreferences(),
);

/// Whether the user has turned on biometric app-lock. Actually gating
/// app resume with this is a future integration step — see
/// lib/core/security/biometric_service.dart for the underlying check.
final biometricLockEnabledProvider = StateProvider<bool>((ref) => false);

/// [DEMO DATA] Consents the user can review/revoke.
final consentRecordsProvider =
    StateNotifierProvider<ConsentRecordsController, List<ConsentRecord>>(
      (ref) => ConsentRecordsController(),
    );

class ConsentRecordsController extends StateNotifier<List<ConsentRecord>> {
  ConsentRecordsController()
    : super([
        ConsentRecord(
          id: 'consent-data-processing',
          title: 'Health data processing',
          description:
              'Allows Health Buxus to store and process your health information so '
              'you can access it in the app.',
          grantedAt: DateTime.now().subtract(const Duration(days: 30)),
          granted: true,
        ),
        ConsentRecord(
          id: 'consent-family-sharing',
          title: 'Family & guest sharing',
          description:
              'Allows explicitly-added family members and healthcare professionals to '
              'see information you choose to share with them.',
          grantedAt: DateTime.now().subtract(const Duration(days: 30)),
          granted: true,
        ),
      ]);

  void setGranted(String id, bool granted) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(granted: granted) else c,
    ];
  }
}

/// [DEMO DATA] Devices previously signed in to this account.
final connectedDevicesProvider = Provider<List<ConnectedDevice>>((ref) {
  final now = DateTime.now();
  return [
    ConnectedDevice(
      id: 'device-1',
      name: 'This device',
      lastActive: now,
      isCurrent: true,
    ),
    ConnectedDevice(
      id: 'device-2',
      name: 'iPhone 14',
      lastActive: now.subtract(const Duration(days: 4)),
      isCurrent: false,
    ),
  ];
});

/// [DEMO DATA] Active sign-in sessions.
final activeSessionsProvider = Provider<List<ActiveSession>>((ref) {
  final now = DateTime.now();
  return [
    ActiveSession(
      id: 'session-1',
      deviceName: 'This device',
      location: 'Bengaluru, IN',
      signedInAt: now.subtract(const Duration(hours: 2)),
      isCurrent: true,
    ),
    ActiveSession(
      id: 'session-2',
      deviceName: 'iPhone 14',
      location: 'Bengaluru, IN',
      signedInAt: now.subtract(const Duration(days: 4)),
      isCurrent: false,
    ),
  ];
});
