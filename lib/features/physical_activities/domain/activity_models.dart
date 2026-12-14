/// Activity categories per Information Design §2.7.
enum ActivityCategory { aerobic, flexibility, muscleStrengthening, other }

extension ActivityCategoryLabel on ActivityCategory {
  String get label => switch (this) {
    ActivityCategory.aerobic => 'Aerobic',
    ActivityCategory.flexibility => 'Flexibility',
    ActivityCategory.muscleStrengthening => 'Muscle-strengthening',
    ActivityCategory.other => 'Other',
  };
}

/// Representative activity names per category, from the doc's lists.
/// "Other" allows free text instead of picking from this list.
const Map<ActivityCategory, List<String>> kActivitySuggestions = {
  ActivityCategory.aerobic: [
    'Walking',
    'Dancing',
    'Swimming',
    'Water aerobics',
    'Jogging / Running',
    'Aerobic exercise classes',
    'Cycling',
    'Gardening (raking, mowing)',
    'Tennis',
    'Golf',
  ],
  ActivityCategory.flexibility: [
    'Stretching',
    'Yoga',
    'Tai Chi / Qi Gong',
    'Pilates',
  ],
  ActivityCategory.muscleStrengthening: [
    'Heavy gardening (digging, shoveling)',
    'Lifting weights',
    'Push-ups',
    'Sit-ups',
    'Resistance bands',
    'Pilates',
  ],
  ActivityCategory.other: [],
};

/// A recurring habit, e.g. "Yoga, 3x/week, since 6 months" — distinct
/// from a one-off logged session (see [ActivityLogEntry]).
class ActivityHabit {
  const ActivityHabit({
    required this.id,
    required this.category,
    required this.name,
    required this.daysPerWeek,
    required this.sinceMonths,
  });

  final String id;
  final ActivityCategory category;
  final String name;
  final int daysPerWeek;

  /// How long this has been a habit, in months.
  final int sinceMonths;

  ActivityHabit copyWith({
    ActivityCategory? category,
    String? name,
    int? daysPerWeek,
    int? sinceMonths,
  }) {
    return ActivityHabit(
      id: id,
      category: category ?? this.category,
      name: name ?? this.name,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      sinceMonths: sinceMonths ?? this.sinceMonths,
    );
  }
}

/// A single dated session log, e.g. "Ran 5km today, 32 minutes".
class ActivityLogEntry {
  const ActivityLogEntry({
    required this.id,
    required this.category,
    required this.name,
    required this.date,
    required this.durationMinutes,
  });

  final String id;
  final ActivityCategory category;
  final String name;
  final DateTime date;
  final int durationMinutes;
}

/// One night's sleep.
class SleepLogEntry {
  const SleepLogEntry({
    required this.id,
    required this.date,
    required this.hours,
  });
  final String id;
  final DateTime date;
  final double hours;
}

/// One day's water intake.
class WaterIntakeEntry {
  const WaterIntakeEntry({
    required this.id,
    required this.date,
    required this.milliliters,
  });
  final String id;
  final DateTime date;
  final int milliliters;
}

/// Simple per-metric daily goal.
class ActivityGoals {
  const ActivityGoals({
    this.dailyActivityMinutes = 30,
    this.dailySleepHours = 8,
    this.dailyWaterMl = 2500,
  });

  final int dailyActivityMinutes;
  final double dailySleepHours;
  final int dailyWaterMl;

  ActivityGoals copyWith({
    int? dailyActivityMinutes,
    double? dailySleepHours,
    int? dailyWaterMl,
  }) {
    return ActivityGoals(
      dailyActivityMinutes: dailyActivityMinutes ?? this.dailyActivityMinutes,
      dailySleepHours: dailySleepHours ?? this.dailySleepHours,
      dailyWaterMl: dailyWaterMl ?? this.dailyWaterMl,
    );
  }
}
