enum MedicineType { tablet, inhaler, dropper, liquid, powder }

extension MedicineTypeLabel on MedicineType {
  String get label => switch (this) {
    MedicineType.tablet => 'Tablet',
    MedicineType.inhaler => 'Inhaler',
    MedicineType.dropper => 'Dropper',
    MedicineType.liquid => 'Liquid',
    MedicineType.powder => 'Powder',
  };
}

enum RepeatSchedule { oneMonth, threeMonths, sixMonths, oneYear }

extension RepeatScheduleLabel on RepeatSchedule {
  String get label => switch (this) {
    RepeatSchedule.oneMonth => '1 month',
    RepeatSchedule.threeMonths => '3 months',
    RepeatSchedule.sixMonths => '6 months',
    RepeatSchedule.oneYear => '1 year',
  };
}

enum MedicationSnoozeDuration { fiveMin, fifteenMin, thirtyMin, oneHour }

extension MedicationSnoozeDurationLabel on MedicationSnoozeDuration {
  String get label => switch (this) {
    MedicationSnoozeDuration.fiveMin => '5 min',
    MedicationSnoozeDuration.fifteenMin => '15 min',
    MedicationSnoozeDuration.thirtyMin => '30 min',
    MedicationSnoozeDuration.oneHour => '1 hour',
  };
}

/// A medicine reminder, per Information Design §5 "Medicine Reminder".
/// Health Buxus never independently changes prescribed medication
/// instructions — this records what the user has entered as prescribed,
/// it does not generate or alter dosing.
class Medication {
  const Medication({
    required this.id,
    required this.name,
    required this.type,
    required this.doseAmount,
    required this.timesPerDay,
    required this.startDate,
    required this.durationDays,
    this.repeatSchedule,
    this.reminderTimes = const [],
    this.alarmEnabled = true,
    this.snoozeDuration = MedicationSnoozeDuration.fifteenMin,
    this.prescriptionImagePath,
  });

  final String id;
  final String name;
  final MedicineType type;
  final String doseAmount;
  final int timesPerDay;
  final DateTime startDate;
  final int durationDays;
  final RepeatSchedule? repeatSchedule;
  final List<TimeOfDayValue> reminderTimes;
  final bool alarmEnabled;
  final MedicationSnoozeDuration snoozeDuration;
  final String? prescriptionImagePath;

  DateTime get endDate => startDate.add(Duration(days: durationDays));

  /// Simple remaining-supply estimate: whole course length minus elapsed
  /// days. Not real inventory tracking — just enough to drive a
  /// "refill soon" badge.
  int get daysRemaining {
    final elapsed = DateTime.now().difference(startDate).inDays;
    final remaining = durationDays - elapsed;
    return remaining < 0 ? 0 : remaining;
  }

  bool refillDueWithin(int thresholdDays) =>
      daysRemaining <= thresholdDays && daysRemaining > 0;

  Medication copyWith({
    String? name,
    MedicineType? type,
    String? doseAmount,
    int? timesPerDay,
    DateTime? startDate,
    int? durationDays,
    RepeatSchedule? repeatSchedule,
    List<TimeOfDayValue>? reminderTimes,
    bool? alarmEnabled,
    MedicationSnoozeDuration? snoozeDuration,
    String? prescriptionImagePath,
  }) {
    return Medication(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      doseAmount: doseAmount ?? this.doseAmount,
      timesPerDay: timesPerDay ?? this.timesPerDay,
      startDate: startDate ?? this.startDate,
      durationDays: durationDays ?? this.durationDays,
      repeatSchedule: repeatSchedule ?? this.repeatSchedule,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      alarmEnabled: alarmEnabled ?? this.alarmEnabled,
      snoozeDuration: snoozeDuration ?? this.snoozeDuration,
      prescriptionImagePath:
          prescriptionImagePath ?? this.prescriptionImagePath,
    );
  }
}

/// A plain time-of-day value independent of Flutter's TimeOfDay, so the
/// domain layer doesn't import package:flutter.
class TimeOfDayValue {
  const TimeOfDayValue({required this.hour, required this.minute});

  final int hour;
  final int minute;

  String get label =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

enum AdherenceStatus { pending, taken, skipped }

/// One scheduled dose and whether the user marked it taken/skipped.
/// This is the data Health Insights (a separate module) later charts as
/// medication adherence.
class MedicationAdherenceEntry {
  const MedicationAdherenceEntry({
    required this.medicationId,
    required this.scheduledTime,
    this.status = AdherenceStatus.pending,
  });

  final String medicationId;
  final DateTime scheduledTime;
  final AdherenceStatus status;

  MedicationAdherenceEntry copyWith({AdherenceStatus? status}) {
    return MedicationAdherenceEntry(
      medicationId: medicationId,
      scheduledTime: scheduledTime,
      status: status ?? this.status,
    );
  }
}
