import '../../../../shared/models/family_member.dart';
import '../../domain/family_health_repository.dart';

/// [DEMO DATA] In-memory stand-in for the real Health Buxus Cloud
/// Platform family-graph API. `FamilyMember` (shared/models) doesn't
/// carry `hospitalAddress` or `sharedProfileIds` — those are tracked
/// here, keyed by userId, rather than extending the shared model from
/// this feature.
class MockFamilyHealthRepository implements FamilyHealthRepository {
  int _seq = 0;
  String _nextId() => 'fam-${_seq++}';

  final List<FamilyMember> _members = [
    const FamilyMember(
      userId: 'sec-1',
      name: 'Priya Narayan',
      role: FamilyRole.secondary,
      relationship: 'Wife',
      mobileNo: '+91 98765 11111',
      gender: 'Female',
    ),
    const FamilyMember(
      userId: 'sec-2',
      name: 'Arjun Narayan',
      role: FamilyRole.secondary,
      relationship: 'Son',
      mobileNo: '+91 98765 22222',
      gender: 'Male',
    ),
    const FamilyMember(
      userId: 'guest-1',
      name: 'Dr. Kavita Rao',
      role: FamilyRole.guest,
      relationship: 'Doctor',
      specialty: 'Cardiology',
      hospitalName: 'Apollo Hospitals',
      mobileNo: '+91 90000 33333',
    ),
  ];

  final Map<String, String> _guestHospitalAddress = {
    'guest-1': '154 Greams Road, Chennai',
  };

  final Map<String, List<String>> _guestSharedProfileIds = {
    'guest-1': ['demo-user-1'],
  };

  final Map<String, FamilyMemberProfileSnapshot> _snapshots = {
    'sec-1': FamilyMemberProfileSnapshot(
      userId: 'sec-1',
      dateOfBirth: DateTime(1992, 7, 3),
      bloodGroup: 'A+',
      knownConditionsCount: 1,
      recordsCount: 4,
    ),
    'sec-2': FamilyMemberProfileSnapshot(
      userId: 'sec-2',
      dateOfBirth: DateTime(2015, 2, 20),
      bloodGroup: 'O+',
      knownConditionsCount: 0,
      recordsCount: 2,
    ),
  };

  // Second Primary user, demonstrating Primary-to-Primary visibility.
  final FamilyMember _otherPrimary = const FamilyMember(
    userId: 'pri-2',
    name: 'Rohit Narayan',
    role: FamilyRole.primary,
    relationship: 'Brother',
    mobileNo: '+91 98765 44444',
    gender: 'Male',
    canViewSecondaryConnections: false,
  );

  final List<FamilyMember> _otherPrimarySecondaries = const [
    FamilyMember(
      userId: 'sec-3',
      name: 'Ananya Narayan',
      role: FamilyRole.secondary,
      relationship: 'Daughter',
      gender: 'Female',
    ),
  ];

  FamilyMember? _otherPrimaryState;

  @override
  Future<List<FamilyMember>> getFamilyMembers() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_members);
  }

  @override
  Future<FamilyMember> addSecondaryMember({
    required String name,
    required String relationship,
    String? mobileNo,
    String? email,
    String? gender,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final member = FamilyMember(
      userId: _nextId(),
      name: name,
      role: FamilyRole.secondary,
      relationship: relationship,
      mobileNo: mobileNo,
      email: email,
      gender: gender,
    );
    _members.add(member);
    return member;
  }

  @override
  Future<FamilyMember> addGuestMember({
    required String name,
    required String specialty,
    String? mobileNo,
    String? email,
    String? gender,
    required String hospitalName,
    required String hospitalAddress,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final id = _nextId();
    final member = FamilyMember(
      userId: id,
      name: name,
      role: FamilyRole.guest,
      relationship: 'Doctor',
      mobileNo: mobileNo,
      email: email,
      gender: gender,
      specialty: specialty,
      hospitalName: hospitalName,
    );
    _members.add(member);
    _guestHospitalAddress[id] = hospitalAddress;
    _guestSharedProfileIds[id] = [];
    return member;
  }

  int _indexOf(String userId) => _members.indexWhere((m) => m.userId == userId);

  @override
  Future<void> delinkMember(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final i = _indexOf(userId);
    if (i == -1) return;
    _members[i] = _copyWithStatus(_members[i], FamilyLinkStatus.delinked);
  }

  @override
  Future<void> relinkMember(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final i = _indexOf(userId);
    if (i == -1) return;
    _members[i] = _copyWithStatus(_members[i], FamilyLinkStatus.active);
  }

  FamilyMember _copyWithStatus(FamilyMember m, FamilyLinkStatus status) =>
      FamilyMember(
        userId: m.userId,
        name: m.name,
        role: m.role,
        relationship: m.relationship,
        mobileNo: m.mobileNo,
        email: m.email,
        gender: m.gender,
        status: status,
        canViewSecondaryConnections: m.canViewSecondaryConnections,
        specialty: m.specialty,
        hospitalName: m.hospitalName,
      );

  @override
  Future<FamilyMemberProfileSnapshot> getProfileSnapshot(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _snapshots[userId] ?? FamilyMemberProfileSnapshot(userId: userId);
  }

  @override
  Future<List<String>> getGuestSharedProfileIds(String guestUserId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.unmodifiable(_guestSharedProfileIds[guestUserId] ?? const []);
  }

  @override
  Future<void> setGuestSharedProfileIds(
    String guestUserId,
    List<String> profileIds,
  ) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _guestSharedProfileIds[guestUserId] = List.of(profileIds);
  }

  @override
  Future<String?> getGuestHospitalAddress(String guestUserId) async {
    return _guestHospitalAddress[guestUserId];
  }

  @override
  Future<List<FamilyMember>> getOtherPrimaryUsers() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [_otherPrimaryState ?? _otherPrimary];
  }

  @override
  Future<List<FamilyMember>> getSecondaryConnectionsOf(
    String primaryUserId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final current = _otherPrimaryState ?? _otherPrimary;
    if (primaryUserId != current.userId ||
        !current.canViewSecondaryConnections) {
      return const [];
    }
    return List.unmodifiable(_otherPrimarySecondaries);
  }

  @override
  Future<void> setOtherPrimaryVisibility(
    String otherPrimaryUserId,
    bool allowed,
  ) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final current = _otherPrimaryState ?? _otherPrimary;
    if (current.userId != otherPrimaryUserId) return;
    _otherPrimaryState = FamilyMember(
      userId: current.userId,
      name: current.name,
      role: current.role,
      relationship: current.relationship,
      mobileNo: current.mobileNo,
      email: current.email,
      gender: current.gender,
      status: current.status,
      canViewSecondaryConnections: allowed,
      specialty: current.specialty,
      hospitalName: current.hospitalName,
    );
  }
}
