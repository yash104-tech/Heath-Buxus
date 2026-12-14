/// How long before the visit the user wants to be notified.
/// Mirrors Information Design §3 "Notify Me" options.
enum NotifyLeadTime {
  oneHour,
  twoHours,
  threeHours,
  sixHours,
  twelveHours,
  oneDay,
}

extension NotifyLeadTimeLabel on NotifyLeadTime {
  String get label => switch (this) {
    NotifyLeadTime.oneHour => '1 hour before',
    NotifyLeadTime.twoHours => '2 hours before',
    NotifyLeadTime.threeHours => '3 hours before',
    NotifyLeadTime.sixHours => '6 hours before',
    NotifyLeadTime.twelveHours => '12 hours before',
    NotifyLeadTime.oneDay => '1 day before',
  };

  Duration get asDuration => switch (this) {
    NotifyLeadTime.oneHour => const Duration(hours: 1),
    NotifyLeadTime.twoHours => const Duration(hours: 2),
    NotifyLeadTime.threeHours => const Duration(hours: 3),
    NotifyLeadTime.sixHours => const Duration(hours: 6),
    NotifyLeadTime.twelveHours => const Duration(hours: 12),
    NotifyLeadTime.oneDay => const Duration(days: 1),
  };
}

enum SnoozeDuration { fiveMin, tenMin, fifteenMin, thirtyMin }

extension SnoozeDurationLabel on SnoozeDuration {
  String get label => switch (this) {
    SnoozeDuration.fiveMin => '5 min',
    SnoozeDuration.tenMin => '10 min',
    SnoozeDuration.fifteenMin => '15 min',
    SnoozeDuration.thirtyMin => '30 min',
  };
}

/// A past or upcoming face-to-face medical encounter, per Information
/// Design §3. Distinct from Appointments: a Visit is the encounter
/// record itself (often logged after the fact), while an Appointment is
/// a scheduled future booking. Linked Medical Records are referenced
/// loosely by id, since that module is owned separately.
class MedicalVisit {
  const MedicalVisit({
    required this.id,
    required this.dateTime,
    required this.doctorName,
    required this.specialty,
    required this.hospitalName,
    this.hospitalAddress,
    this.symptoms,
    this.notifyEnabled = false,
    this.notifyLeadTime,
    this.snoozeEnabled = false,
    this.snoozeDuration,
    this.linkedRecordIds = const [],
    this.notes,
  });

  final String id;
  final DateTime dateTime;
  final String doctorName;
  final String specialty;
  final String hospitalName;
  final String? hospitalAddress;
  final String? symptoms;
  final bool notifyEnabled;
  final NotifyLeadTime? notifyLeadTime;
  final bool snoozeEnabled;
  final SnoozeDuration? snoozeDuration;
  final List<String> linkedRecordIds;
  final String? notes;

  bool get isUpcoming => dateTime.isAfter(DateTime.now());

  MedicalVisit copyWith({
    DateTime? dateTime,
    String? doctorName,
    String? specialty,
    String? hospitalName,
    String? hospitalAddress,
    String? symptoms,
    bool? notifyEnabled,
    NotifyLeadTime? notifyLeadTime,
    bool? snoozeEnabled,
    SnoozeDuration? snoozeDuration,
    List<String>? linkedRecordIds,
    String? notes,
  }) {
    return MedicalVisit(
      id: id,
      dateTime: dateTime ?? this.dateTime,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      hospitalName: hospitalName ?? this.hospitalName,
      hospitalAddress: hospitalAddress ?? this.hospitalAddress,
      symptoms: symptoms ?? this.symptoms,
      notifyEnabled: notifyEnabled ?? this.notifyEnabled,
      notifyLeadTime: notifyLeadTime ?? this.notifyLeadTime,
      snoozeEnabled: snoozeEnabled ?? this.snoozeEnabled,
      snoozeDuration: snoozeDuration ?? this.snoozeDuration,
      linkedRecordIds: linkedRecordIds ?? this.linkedRecordIds,
      notes: notes ?? this.notes,
    );
  }
}
