/// Mirrors the "notify me" / snooze pattern used for Medical Visits.
/// Kept as an independent enum (not imported from medical_visits) so the
/// two features' domain layers don't couple to each other, at the cost
/// of this small duplication.
enum AppointmentNotifyLeadTime {
  oneHour,
  twoHours,
  threeHours,
  sixHours,
  twelveHours,
  oneDay,
}

extension AppointmentNotifyLeadTimeLabel on AppointmentNotifyLeadTime {
  String get label => switch (this) {
    AppointmentNotifyLeadTime.oneHour => '1 hour before',
    AppointmentNotifyLeadTime.twoHours => '2 hours before',
    AppointmentNotifyLeadTime.threeHours => '3 hours before',
    AppointmentNotifyLeadTime.sixHours => '6 hours before',
    AppointmentNotifyLeadTime.twelveHours => '12 hours before',
    AppointmentNotifyLeadTime.oneDay => '1 day before',
  };
}

enum AppointmentSnoozeDuration { fiveMin, fifteenMin, thirtyMin, oneHour }

extension AppointmentSnoozeDurationLabel on AppointmentSnoozeDuration {
  String get label => switch (this) {
    AppointmentSnoozeDuration.fiveMin => '5 min',
    AppointmentSnoozeDuration.fifteenMin => '15 min',
    AppointmentSnoozeDuration.thirtyMin => '30 min',
    AppointmentSnoozeDuration.oneHour => '1 hour',
  };
}

enum AppointmentStatus { scheduled, completed, cancelled, rescheduled }

/// A single entry in an appointment's reschedule history.
class RescheduleEvent {
  const RescheduleEvent({
    required this.fromDateTime,
    required this.toDateTime,
    this.reason,
  });

  final DateTime fromDateTime;
  final DateTime toDateTime;
  final String? reason;
}

/// A scheduled future booking with a doctor/hospital, per Information
/// Design's Appointments module. Distinct from a logged Medical Visit.
class Appointment {
  const Appointment({
    required this.id,
    required this.doctorName,
    required this.specialty,
    required this.hospitalName,
    required this.dateTime,
    this.status = AppointmentStatus.scheduled,
    this.notifyEnabled = false,
    this.notifyLeadTime,
    this.snoozeEnabled = false,
    this.snoozeDuration,
    this.cancellationReason,
    this.rescheduleHistory = const [],
  });

  final String id;
  final String doctorName;
  final String specialty;
  final String hospitalName;
  final DateTime dateTime;
  final AppointmentStatus status;
  final bool notifyEnabled;
  final AppointmentNotifyLeadTime? notifyLeadTime;
  final bool snoozeEnabled;
  final AppointmentSnoozeDuration? snoozeDuration;
  final String? cancellationReason;
  final List<RescheduleEvent> rescheduleHistory;

  bool get isUpcoming =>
      status == AppointmentStatus.scheduled && dateTime.isAfter(DateTime.now());

  Appointment copyWith({
    String? doctorName,
    String? specialty,
    String? hospitalName,
    DateTime? dateTime,
    AppointmentStatus? status,
    bool? notifyEnabled,
    AppointmentNotifyLeadTime? notifyLeadTime,
    bool? snoozeEnabled,
    AppointmentSnoozeDuration? snoozeDuration,
    String? cancellationReason,
    List<RescheduleEvent>? rescheduleHistory,
  }) {
    return Appointment(
      id: id,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      hospitalName: hospitalName ?? this.hospitalName,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      notifyEnabled: notifyEnabled ?? this.notifyEnabled,
      notifyLeadTime: notifyLeadTime ?? this.notifyLeadTime,
      snoozeEnabled: snoozeEnabled ?? this.snoozeEnabled,
      snoozeDuration: snoozeDuration ?? this.snoozeDuration,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      rescheduleHistory: rescheduleHistory ?? this.rescheduleHistory,
    );
  }
}
