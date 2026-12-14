import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../shared/models/family_member.dart';
import '../../application/family_health_providers.dart';

class FamilyMemberDetailScreen extends ConsumerWidget {
  const FamilyMemberDetailScreen({super.key, required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(member.name)),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          HBSectionCard(
            title: 'About',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.role == FamilyRole.guest
                      ? '${member.specialty ?? ''} • ${member.hospitalName ?? ''}'
                      : member.relationship,
                ),
                if (member.mobileNo != null) Text(member.mobileNo!),
                if (member.email != null) Text(member.email!),
                if (member.role == FamilyRole.guest)
                  FutureBuilder<String?>(
                    future: ref
                        .read(familyHealthRepositoryProvider)
                        .getGuestHospitalAddress(member.userId),
                    builder: (context, snapshot) => Text(snapshot.data ?? ''),
                  ),
              ],
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          if (member.role == FamilyRole.guest)
            _GuestSharingCard(guestUserId: member.userId)
          else
            _ProfileSnapshotCard(userId: member.userId),
          const SizedBox(height: HBSpacing.lg),
          HBSectionCard(
            title: 'Communication',
            child: Row(
              children: [
                Expanded(
                  child: Tooltip(
                    message: 'In-app chat is not yet implemented.',
                    child: OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.chat_outlined),
                      label: const Text('Chat'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSnapshotCard extends ConsumerWidget {
  const _ProfileSnapshotCard({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(profileSnapshotProvider(userId));
    return HBSectionCard(
      title: 'Health snapshot',
      child: HBAsyncValueView(
        value: snapshot,
        data: (s) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Blood group: ${s.bloodGroup ?? 'Not set'}'),
            Text(
              'Date of birth: '
              '${s.dateOfBirth != null ? '${s.dateOfBirth!.day}/${s.dateOfBirth!.month}/${s.dateOfBirth!.year}' : 'Not set'}',
            ),
            Text('Known conditions: ${s.knownConditionsCount}'),
            Text('Medical records: ${s.recordsCount}'),
          ],
        ),
      ),
    );
  }
}

class _GuestSharingCard extends ConsumerWidget {
  const _GuestSharingCard({required this.guestUserId});

  final String guestUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shared = ref.watch(guestSharedProfileIdsProvider(guestUserId));
    // Demo sharing targets: the current (Primary) user plus each active
    // Secondary member, identified by userId — a real implementation
    // would pull this list from the Personal Health module.
    final members = ref.watch(familyMembersProvider);

    return HBSectionCard(
      title: 'Shared with this guest',
      child: HBAsyncValueView(
        value: shared,
        data: (sharedIds) {
          return members.when(
            data: (all) {
              final secondaries = all
                  .where((m) => m.role == FamilyRole.secondary)
                  .toList();
              final shareables = [
                ('demo-user-1', 'My profile'),
                ...secondaries.map((m) => (m.userId, m.name)),
              ];
              return Column(
                children: shareables.map((entry) {
                  final (id, label) = entry;
                  final isShared = sharedIds.contains(id);
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(label),
                    value: isShared,
                    onChanged: (value) {
                      final updated = List<String>.from(sharedIds);
                      if (value) {
                        updated.add(id);
                      } else {
                        updated.remove(id);
                      }
                      ref
                          .read(familyHealthControllerProvider.notifier)
                          .setGuestSharedProfileIds(guestUserId, updated);
                    },
                  );
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Text('$e'),
          );
        },
      ),
    );
  }
}
