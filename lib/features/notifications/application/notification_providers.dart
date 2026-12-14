import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_notification_repository.dart';
import '../domain/notification_models.dart';
import '../domain/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return MockNotificationRepository();
});

class NotificationListController extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() {
    return ref.read(notificationRepositoryProvider).fetchAll();
  }

  Future<void> markRead(String id) async {
    await ref.read(notificationRepositoryProvider).markRead(id);
    state = AsyncData(
      await ref.read(notificationRepositoryProvider).fetchAll(),
    );
  }

  Future<void> markAllRead() async {
    await ref.read(notificationRepositoryProvider).markAllRead();
    state = AsyncData(
      await ref.read(notificationRepositoryProvider).fetchAll(),
    );
  }

  Future<void> delete(String id) async {
    await ref.read(notificationRepositoryProvider).delete(id);
    state = AsyncData(
      await ref.read(notificationRepositoryProvider).fetchAll(),
    );
  }
}

final notificationListControllerProvider =
    AsyncNotifierProvider<NotificationListController, List<AppNotification>>(
      NotificationListController.new,
    );

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications =
      ref.watch(notificationListControllerProvider).valueOrNull ?? const [];
  return notifications.where((n) => !n.read).length;
});

class NotificationPreferencesController
    extends AsyncNotifier<NotificationPreferences> {
  @override
  Future<NotificationPreferences> build() {
    return ref.read(notificationRepositoryProvider).fetchPreferences();
  }

  Future<void> toggle(
    NotificationCategory category,
    NotificationChannel channel,
  ) async {
    final updated = await ref
        .read(notificationRepositoryProvider)
        .togglePreference(category, channel);
    state = AsyncData(updated);
  }
}

final notificationPreferencesControllerProvider =
    AsyncNotifierProvider<
      NotificationPreferencesController,
      NotificationPreferences
    >(NotificationPreferencesController.new);
