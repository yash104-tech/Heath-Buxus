import '../../domain/notification_models.dart';
import '../../domain/notification_repository.dart';

/// [DEMO DATA] In-memory seeded notifications for UI preview only.
///
/// A real backend would push these via FCM/SNS and persist read state
/// server-side so it is consistent across devices.
class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository() {
    final now = DateTime.now();
    _notifications = [
      AppNotification(
        id: 'n1',
        category: NotificationCategory.medicationReminder,
        title: 'Time for Metformin 500mg',
        body: 'Your morning dose is due now.',
        createdAt: now.subtract(const Duration(minutes: 20)),
        deepLinkHint: 'Medications > Metformin',
      ),
      AppNotification(
        id: 'n2',
        category: NotificationCategory.appointmentReminder,
        title: 'Upcoming visit tomorrow',
        body: 'Dr. Sharma — General check-up at 10:30 AM.',
        createdAt: now.subtract(const Duration(hours: 2)),
        deepLinkHint: 'Appointments > Dr. Sharma visit',
      ),
      AppNotification(
        id: 'n3',
        category: NotificationCategory.familyUpdate,
        title: 'New family member added',
        body: 'Asha Narayan was added as a Secondary member.',
        createdAt: now.subtract(const Duration(hours: 5)),
        read: true,
        deepLinkHint: 'Family Health > Asha Narayan',
      ),
      AppNotification(
        id: 'n4',
        category: NotificationCategory.healthInsight,
        title: 'Your blood pressure trend is stable',
        body: 'Readings this week stayed in the normal range.',
        createdAt: now.subtract(const Duration(hours: 9)),
        deepLinkHint: 'Health Insights > Blood pressure',
      ),
      AppNotification(
        id: 'n5',
        category: NotificationCategory.blogRecommendation,
        title: 'New article: Managing Diabetes Day-to-Day',
        body: 'Recommended based on your health profile.',
        createdAt: now.subtract(const Duration(days: 1)),
        read: true,
        deepLinkHint: 'Health Education > Managing Diabetes Day-to-Day',
      ),
      AppNotification(
        id: 'n6',
        category: NotificationCategory.system,
        title: 'Security check-in',
        body: 'Your account was signed in from a new device.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        deepLinkHint: 'Settings > Security',
      ),
      AppNotification(
        id: 'n7',
        category: NotificationCategory.medicationReminder,
        title: 'Evening dose reminder',
        body: 'Atorvastatin 10mg — take with dinner.',
        createdAt: now.subtract(const Duration(days: 1, hours: 10)),
        read: true,
        deepLinkHint: 'Medications > Atorvastatin',
      ),
      AppNotification(
        id: 'n8',
        category: NotificationCategory.appointmentReminder,
        title: 'Appointment confirmed',
        body: 'Your diagnostic lab visit was confirmed for Friday.',
        createdAt: now.subtract(const Duration(days: 2)),
        read: true,
        deepLinkHint: 'Appointments > Diagnostic lab visit',
      ),
      AppNotification(
        id: 'n9',
        category: NotificationCategory.familyUpdate,
        title: 'Guest access granted',
        body: 'Dr. Mehta can now view shared health records.',
        createdAt: now.subtract(const Duration(days: 3)),
        read: true,
        deepLinkHint: 'Family Health > Dr. Mehta',
      ),
    ];
  }

  late List<AppNotification> _notifications;
  NotificationPreferences _preferences = NotificationPreferences.defaults();

  @override
  Future<List<AppNotification>> fetchAll() async {
    final sorted = [..._notifications]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<AppNotification> markRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) {
      throw StateError('Notification $id not found');
    }
    final updated = _notifications[index].copyWith(read: true);
    _notifications[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    _notifications.removeWhere((n) => n.id == id);
  }

  @override
  Future<void> markAllRead() async {
    _notifications = [for (final n in _notifications) n.copyWith(read: true)];
  }

  @override
  Future<NotificationPreferences> fetchPreferences() async => _preferences;

  @override
  Future<NotificationPreferences> togglePreference(
    NotificationCategory category,
    NotificationChannel channel,
  ) async {
    _preferences = _preferences.toggled(category, channel);
    return _preferences;
  }
}
