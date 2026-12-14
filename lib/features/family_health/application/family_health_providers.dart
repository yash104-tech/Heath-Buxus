import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/family_member.dart';
import '../../../shared/services/subscription_service.dart';
import '../data/repositories/mock_family_health_repository.dart';
import '../domain/family_health_repository.dart';

export '../domain/family_health_repository.dart'
    show FamilyMemberProfileSnapshot;

final familyHealthRepositoryProvider = Provider<FamilyHealthRepository>((ref) {
  return MockFamilyHealthRepository();
});

final familyMembersProvider = FutureProvider.autoDispose<List<FamilyMember>>((
  ref,
) async {
  final repo = ref.watch(familyHealthRepositoryProvider);
  return repo.getFamilyMembers();
});

final otherPrimaryUsersProvider =
    FutureProvider.autoDispose<List<FamilyMember>>((ref) async {
      final repo = ref.watch(familyHealthRepositoryProvider);
      return repo.getOtherPrimaryUsers();
    });

final secondaryConnectionsOfProvider = FutureProvider.autoDispose
    .family<List<FamilyMember>, String>((ref, primaryUserId) async {
      final repo = ref.watch(familyHealthRepositoryProvider);
      return repo.getSecondaryConnectionsOf(primaryUserId);
    });

final guestSharedProfileIdsProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, guestUserId) async {
      final repo = ref.watch(familyHealthRepositoryProvider);
      return repo.getGuestSharedProfileIds(guestUserId);
    });

final profileSnapshotProvider = FutureProvider.autoDispose
    .family<FamilyMemberProfileSnapshot, String>((ref, userId) async {
      final repo = ref.watch(familyHealthRepositoryProvider);
      return repo.getProfileSnapshot(userId);
    });

/// Mutating actions for the Family Health screens. Kept as a notifier so
/// screens have one place to call add/delink/relink/share and refresh
/// the relevant providers afterward.
class FamilyHealthController extends Notifier<void> {
  @override
  void build() {}

  Future<String?> addSecondaryMember({
    required String name,
    required String relationship,
    String? mobileNo,
    String? email,
    String? gender,
  }) async {
    final subscription = ref.read(subscriptionStateProvider);
    if (!subscription.canAddFamilyMember) {
      return 'Your current plan does not include adding family members. '
          'Upgrade to Health Buxus Cloud to add up to ${SubscriptionState.cloudFamilySlots} '
          'family members.';
    }

    final repo = ref.read(familyHealthRepositoryProvider);
    await repo.addSecondaryMember(
      name: name,
      relationship: relationship,
      mobileNo: mobileNo,
      email: email,
      gender: gender,
    );
    ref
        .read(subscriptionStateProvider.notifier)
        .update(
          (s) => SubscriptionState(
            plan: s.plan,
            extraFamilySlotsUsed: s.extraFamilySlotsUsed + 1,
          ),
        );
    ref.invalidate(familyMembersProvider);
    return null;
  }

  Future<void> addGuestMember({
    required String name,
    required String specialty,
    String? mobileNo,
    String? email,
    String? gender,
    required String hospitalName,
    required String hospitalAddress,
  }) async {
    final repo = ref.read(familyHealthRepositoryProvider);
    await repo.addGuestMember(
      name: name,
      specialty: specialty,
      mobileNo: mobileNo,
      email: email,
      gender: gender,
      hospitalName: hospitalName,
      hospitalAddress: hospitalAddress,
    );
    ref.invalidate(familyMembersProvider);
  }

  Future<void> delinkMember(String userId) async {
    await ref.read(familyHealthRepositoryProvider).delinkMember(userId);
    ref.invalidate(familyMembersProvider);
  }

  Future<void> relinkMember(String userId) async {
    await ref.read(familyHealthRepositoryProvider).relinkMember(userId);
    ref.invalidate(familyMembersProvider);
  }

  Future<void> setGuestSharedProfileIds(
    String guestUserId,
    List<String> profileIds,
  ) async {
    await ref
        .read(familyHealthRepositoryProvider)
        .setGuestSharedProfileIds(guestUserId, profileIds);
    ref.invalidate(guestSharedProfileIdsProvider(guestUserId));
  }

  Future<void> setOtherPrimaryVisibility(
    String otherPrimaryUserId,
    bool allowed,
  ) async {
    await ref
        .read(familyHealthRepositoryProvider)
        .setOtherPrimaryVisibility(otherPrimaryUserId, allowed);
    ref.invalidate(otherPrimaryUsersProvider);
    ref.invalidate(secondaryConnectionsOfProvider(otherPrimaryUserId));
  }
}

final familyHealthControllerProvider =
    NotifierProvider<FamilyHealthController, void>(FamilyHealthController.new);
