import '../../../shared/models/family_member.dart';

/// A minimal profile snapshot shown on a family member's detail screen.
/// Deliberately not the full `HealthProfile` shape (owned by the
/// Personal Health module) — just enough to make the detail screen
/// meaningful without reaching into another module's domain layer.
class FamilyMemberProfileSnapshot {
  const FamilyMemberProfileSnapshot({
    required this.userId,
    this.dateOfBirth,
    this.bloodGroup,
    this.knownConditionsCount = 0,
    this.recordsCount = 0,
  });

  final String userId;
  final DateTime? dateOfBirth;
  final String? bloodGroup;
  final int knownConditionsCount;
  final int recordsCount;
}

/// Abstract boundary for Family Health. A real implementation would call
/// the Health Buxus Cloud Platform API; until then every screen is wired
/// against [MockFamilyHealthRepository] only.
abstract interface class FamilyHealthRepository {
  /// All members linked to the current Primary user: Secondary and Guest
  /// members (active and delinked), plus other Primary users who share a
  /// connection with the current user (see [canViewSecondaryConnections]).
  Future<List<FamilyMember>> getFamilyMembers();

  Future<FamilyMember> addSecondaryMember({
    required String name,
    required String relationship,
    String? mobileNo,
    String? email,
    String? gender,
  });

  Future<FamilyMember> addGuestMember({
    required String name,
    required String specialty,
    String? mobileNo,
    String? email,
    String? gender,
    required String hospitalName,
    required String hospitalAddress,
  });

  /// Sets status to delinked. Never deletes the member or their data.
  Future<void> delinkMember(String userId);

  /// Restores a delinked member to active.
  Future<void> relinkMember(String userId);

  Future<FamilyMemberProfileSnapshot> getProfileSnapshot(String userId);

  /// `hospitalAddress` isn't part of the shared `FamilyMember` model, so
  /// it's tracked and retrieved separately here.
  Future<String?> getGuestHospitalAddress(String guestUserId);

  // --- Guest sharing ---
  Future<List<String>> getGuestSharedProfileIds(String guestUserId);
  Future<void> setGuestSharedProfileIds(
    String guestUserId,
    List<String> profileIds,
  );

  // --- Primary-to-Primary visibility (Information Design §7.1) ---
  /// Other Primary users connected to the current user, each carrying
  /// whether *they* have allowed the current user to see their Secondary
  /// connections (`canViewSecondaryConnections`).
  Future<List<FamilyMember>> getOtherPrimaryUsers();

  /// Secondary connections of [primaryUserId]. Returns an empty list if
  /// that Primary has not granted visibility — callers should check
  /// `canViewSecondaryConnections` on the corresponding [FamilyMember]
  /// from [getOtherPrimaryUsers] before calling this, rather than relying
  /// on an empty list to mean "no connections".
  Future<List<FamilyMember>> getSecondaryConnectionsOf(String primaryUserId);

  /// Demo-only toggle standing in for the other Primary user's own app
  /// granting/revoking visibility — in the real product this is an
  /// action taken from *their* account, not the current user's.
  Future<void> setOtherPrimaryVisibility(
    String otherPrimaryUserId,
    bool allowed,
  );
}
