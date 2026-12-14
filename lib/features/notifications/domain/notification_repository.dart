import 'notification_models.dart';

/// Abstraction over notification storage/delivery.
///
/// A real implementation would be backed by FCM (push), AWS SES (email) and
/// an SMS gateway, with the notification feed synced from a server-side
/// notification center. This interface only covers local, already-delivered
/// notifications plus user preferences.
abstract class NotificationRepository {
  Future<List<AppNotification>> fetchAll();

  Future<AppNotification> markRead(String id);

  Future<void> delete(String id);

  Future<void> markAllRead();

  Future<NotificationPreferences> fetchPreferences();

  Future<NotificationPreferences> togglePreference(
    NotificationCategory category,
    NotificationChannel channel,
  );
}
