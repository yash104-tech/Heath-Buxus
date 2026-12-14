import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/notification_providers.dart';
import '../../domain/notification_models.dart';
import 'notification_preferences_screen.dart';

class NotificationCenterScreen extends ConsumerWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: () => ref
                .read(notificationListControllerProvider.notifier)
                .markAllRead(),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Preferences',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const NotificationPreferencesScreen(),
              ),
            ),
          ),
        ],
      ),
      body: HBAsyncValueView(
        value: notificationsAsync,
        data: (notifications) {
          if (notifications.isEmpty) {
            return const HBEmptyState(
              icon: Icons.notifications_none,
              title: 'No notifications yet',
              message: 'Reminders and updates will show up here.',
            );
          }
          final unread = notifications.where((n) => !n.read).toList();
          final read = notifications.where((n) => n.read).toList();

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: HBSpacing.md),
            children: [
              if (unread.isNotEmpty) ...[
                _SectionHeader('Unread (${unread.length})'),
                for (final n in unread) _NotificationTile(notification: n),
              ],
              if (read.isNotEmpty) ...[
                _SectionHeader('Earlier'),
                for (final n in read) _NotificationTile(notification: n),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HBSpacing.lg,
        HBSpacing.md,
        HBSpacing.lg,
        HBSpacing.sm,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: HBColors.textSecondary),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.notification});

  final AppNotification notification;

  IconData _iconFor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.medicationReminder:
        return Icons.medication_outlined;
      case NotificationCategory.appointmentReminder:
        return Icons.event_outlined;
      case NotificationCategory.familyUpdate:
        return Icons.family_restroom_outlined;
      case NotificationCategory.healthInsight:
        return Icons.insights_outlined;
      case NotificationCategory.blogRecommendation:
        return Icons.article_outlined;
      case NotificationCategory.system:
        return Icons.shield_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: HBColors.danger,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: HBSpacing.lg),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => ref
          .read(notificationListControllerProvider.notifier)
          .delete(notification.id),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: notification.read
              ? HBColors.neutral200
              : HBColors.primary.withValues(alpha: 0.15),
          child: Icon(
            _iconFor(notification.category),
            color: notification.read
                ? HBColors.textSecondary
                : HBColors.primary,
          ),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.read ? FontWeight.normal : FontWeight.w700,
          ),
        ),
        subtitle: Text(notification.body),
        trailing: notification.read
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: HBColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: () {
          if (!notification.read) {
            ref
                .read(notificationListControllerProvider.notifier)
                .markRead(notification.id);
          }
        },
      ),
    );
  }
}
