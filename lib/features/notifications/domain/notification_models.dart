/// Categories of notifications the app can generate.
enum NotificationCategory {
  medicationReminder,
  appointmentReminder,
  familyUpdate,
  healthInsight,
  blogRecommendation,
  system,
}

extension NotificationCategoryLabel on NotificationCategory {
  String get label {
    switch (this) {
      case NotificationCategory.medicationReminder:
        return 'Medication reminders';
      case NotificationCategory.appointmentReminder:
        return 'Appointment reminders';
      case NotificationCategory.familyUpdate:
        return 'Family updates';
      case NotificationCategory.healthInsight:
        return 'Health insights';
      case NotificationCategory.blogRecommendation:
        return 'Blog recommendations';
      case NotificationCategory.system:
        return 'System & account';
    }
  }
}

/// Delivery channels a notification preference can be toggled for.
enum NotificationChannel { push, email, sms }

extension NotificationChannelLabel on NotificationChannel {
  String get label {
    switch (this) {
      case NotificationChannel.push:
        return 'App push';
      case NotificationChannel.email:
        return 'Email';
      case NotificationChannel.sms:
        return 'SMS';
    }
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.deepLinkHint,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  /// Free-text hint about where this notification would navigate to
  /// once real deep-linking into other modules is wired up.
  final String? deepLinkHint;

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      category: category,
      title: title,
      body: body,
      createdAt: createdAt,
      read: read ?? this.read,
      deepLinkHint: deepLinkHint,
    );
  }
}

/// Per-category, per-channel opt-in preferences.
class NotificationPreferences {
  const NotificationPreferences({required this.enabledChannels});

  /// Maps category -> set of channels currently enabled for it.
  final Map<NotificationCategory, Set<NotificationChannel>> enabledChannels;

  bool isEnabled(NotificationCategory category, NotificationChannel channel) {
    return enabledChannels[category]?.contains(channel) ?? false;
  }

  NotificationPreferences toggled(
    NotificationCategory category,
    NotificationChannel channel,
  ) {
    final next = {
      for (final entry in enabledChannels.entries) entry.key: {...entry.value},
    };
    final current = next.putIfAbsent(category, () => <NotificationChannel>{});
    if (current.contains(channel)) {
      current.remove(channel);
    } else {
      current.add(channel);
    }
    return NotificationPreferences(enabledChannels: next);
  }

  static NotificationPreferences defaults() {
    return NotificationPreferences(
      enabledChannels: {
        for (final category in NotificationCategory.values)
          category: {NotificationChannel.push},
      },
    );
  }
}
