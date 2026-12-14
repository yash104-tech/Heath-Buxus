import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/shadow_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/staggered_fade_in.dart';
import '../../../../shared/models/family_member.dart';
import '../../application/family_health_providers.dart';
import 'add_guest_member_screen.dart';
import 'add_secondary_member_screen.dart';
import 'family_member_detail_screen.dart';
import 'other_primary_connections_screen.dart';

/// Family tab: Primary/Secondary/Guest members per Information Design §7.
class FamilyHealthScreen extends ConsumerWidget {
  const FamilyHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(familyMembersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView(
        value: members,
        onRetry: () => ref.invalidate(familyMembersProvider),
        data: (list) {
          final active = list.where((m) => m.status == FamilyLinkStatus.active).toList();
          final delinked = list.where((m) => m.status == FamilyLinkStatus.delinked).toList();

          if (active.isEmpty && delinked.isEmpty) {
            return HBEmptyState(
              icon: Icons.groups_outlined,
              title: 'No family members yet',
              message: 'Add a family member or an authorized healthcare professional.',
              actionLabel: 'Add member',
              onAction: () => _showAddChoice(context),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(HBSpacing.lg),
            children: [
              HBStaggerFadeIn(
                index: 0,
                child: const _OtherPrimaryCard(),
              ),
              const SizedBox(height: HBSpacing.xl),
              Text('Active', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: HBSpacing.sm),
              if (active.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: HBSpacing.md),
                  child: Text(
                    'No active family members.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
                for (final (i, m) in active.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: HBSpacing.sm),
                    child: HBStaggerFadeIn(
                      index: i + 1,
                      child: _FamilyMemberTile(member: m),
                    ),
                  ),
              if (delinked.isNotEmpty) ...[
                const SizedBox(height: HBSpacing.lg),
                Text('Delinked', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: HBSpacing.sm),
                for (final (i, m) in delinked.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: HBSpacing.sm),
                    child: HBStaggerFadeIn(
                      index: i + active.length + 1,
                      child: _FamilyMemberTile(member: m),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddChoice(context),
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
    );
  }

  void _showAddChoice(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: HBSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: HBSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(HBRadius.pill),
                ),
              ),
              _AddChoiceTile(
                icon: Icons.family_restroom_rounded,
                color: HBColors.primary,
                title: 'Add family member',
                subtitle: 'Secondary account you manage',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddSecondaryMemberScreen()),
                  );
                },
              ),
              _AddChoiceTile(
                icon: Icons.medical_services_rounded,
                color: HBColors.accent,
                title: 'Add healthcare professional',
                subtitle: 'Guest with view-only access you control',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddGuestMemberScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtherPrimaryCard extends StatelessWidget {
  const _OtherPrimaryCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(HBRadius.lg),
        border: Border.all(color: theme.colorScheme.outline),
        boxShadow: HBShadows.card(),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HBRadius.lg)),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: HBColors.indigo500.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(HBRadius.sm),
          ),
          child: const Icon(Icons.supervisor_account_rounded, color: HBColors.indigo500),
        ),
        title: const Text('Other Primary connections'),
        subtitle: const Text('See family linked to another Primary account'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const OtherPrimaryConnectionsScreen()),
        ),
      ),
    );
  }
}

class _AddChoiceTile extends StatelessWidget {
  const _AddChoiceTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(HBRadius.sm),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}

class _FamilyMemberTile extends ConsumerWidget {
  const _FamilyMemberTile({required this.member});

  final FamilyMember member;

  static Color _roleColor(FamilyMember member) => switch (member.role) {
    FamilyRole.primary => HBColors.primary,
    FamilyRole.secondary => HBColors.indigo500,
    FamilyRole.guest => HBColors.accent,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDelinked = member.status == FamilyLinkStatus.delinked;
    final color = _roleColor(member);

    return Opacity(
      opacity: isDelinked ? 0.55 : 1,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(HBRadius.lg),
          border: Border.all(color: theme.colorScheme.outline),
          boxShadow: isDelinked ? null : HBShadows.card(),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HBRadius.lg)),
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(
              member.role == FamilyRole.guest
                  ? Icons.medical_services_rounded
                  : Icons.person_rounded,
              color: color,
            ),
          ),
          title: Text(member.name),
          subtitle: Text(
            member.role == FamilyRole.guest
                ? '${member.specialty ?? 'Doctor'} • ${member.hospitalName ?? ''}'
                : member.relationship,
          ),
          onTap: isDelinked
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => FamilyMemberDetailScreen(member: member)),
                ),
          trailing: isDelinked
              ? TextButton(
                  onPressed: () =>
                      ref.read(familyHealthControllerProvider.notifier).relinkMember(member.userId),
                  child: const Text('Re-add'),
                )
              : IconButton(
                  icon: const Icon(Icons.link_off_rounded),
                  tooltip: 'Delink',
                  onPressed: () async {
                    final confirmed = await showHBConfirmDialog(
                      context,
                      title: 'Delink ${member.name}?',
                      message:
                          'Their account and records are kept — you can re-add them later. '
                          'You will stop seeing their information until then.',
                      confirmLabel: 'Delink',
                      destructive: true,
                    );
                    if (confirmed) {
                      // ignore: use_build_context_synchronously
                      ref.read(familyHealthControllerProvider.notifier).delinkMember(member.userId);
                    }
                  },
                ),
        ),
      ),
    );
  }
}
