/// A consent the user previously gave (e.g. during onboarding), shown
/// back to them so they can review or revoke it.
class ConsentRecord {
  const ConsentRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.grantedAt,
    required this.granted,
  });

  final String id;
  final String title;
  final String description;
  final DateTime grantedAt;
  final bool granted;

  ConsentRecord copyWith({bool? granted}) => ConsentRecord(
    id: id,
    title: title,
    description: description,
    grantedAt: grantedAt,
    granted: granted ?? this.granted,
  );
}

/// [DEMO DATA] A device previously signed in to this account.
class ConnectedDevice {
  const ConnectedDevice({
    required this.id,
    required this.name,
    required this.lastActive,
    required this.isCurrent,
  });

  final String id;
  final String name;
  final DateTime lastActive;
  final bool isCurrent;
}

/// [DEMO DATA] An active sign-in session.
class ActiveSession {
  const ActiveSession({
    required this.id,
    required this.deviceName,
    required this.location,
    required this.signedInAt,
    required this.isCurrent,
  });

  final String id;
  final String deviceName;
  final String location;
  final DateTime signedInAt;
  final bool isCurrent;
}

class PrivacyPreferences {
  const PrivacyPreferences({this.shareAnonymizedDataForResearch = false});

  final bool shareAnonymizedDataForResearch;

  PrivacyPreferences copyWith({bool? shareAnonymizedDataForResearch}) =>
      PrivacyPreferences(
        shareAnonymizedDataForResearch:
            shareAnonymizedDataForResearch ??
            this.shareAnonymizedDataForResearch,
      );
}
