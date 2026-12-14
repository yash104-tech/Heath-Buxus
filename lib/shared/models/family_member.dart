/// The three user roles from Information Design §7. A Primary user is a
/// paying subscriber and account admin; a Secondary user is added by a
/// Primary and manages their own data; a Guest is typically a healthcare
/// professional with read-only access to explicitly shared records.
enum FamilyRole { primary, secondary, guest }

enum FamilyLinkStatus { active, delinked }

class FamilyMember {
  const FamilyMember({
    required this.userId,
    required this.name,
    required this.role,
    required this.relationship,
    this.mobileNo,
    this.email,
    this.gender,
    this.status = FamilyLinkStatus.active,
    this.canViewSecondaryConnections = false,
    this.specialty,
    this.hospitalName,
  });

  final String userId;
  final String name;
  final FamilyRole role;

  /// e.g. "Son", "Wife", "Mother" for Primary/Secondary; "Doctor" for Guest.
  final String relationship;
  final String? mobileNo;
  final String? email;
  final String? gender;

  /// Per Information Design §7.1: removing a Secondary member delinks,
  /// it never deletes their account or data. A delinked member must be
  /// re-added to become visible again.
  final FamilyLinkStatus status;

  /// Only meaningful between two Primary users: whether this Primary has
  /// allowed another Primary to see their Secondary connections.
  final bool canViewSecondaryConnections;

  // Guest-only fields (Information Design §7.3)
  final String? specialty;
  final String? hospitalName;
}
