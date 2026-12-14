/// A single clinical vitals entry, per Information Design §2.2. Fields
/// are optional because a user may log only some of them on a given day
/// (e.g. just blood pressure, not a full panel).
class VitalsEntry {
  const VitalsEntry({
    required this.id,
    required this.recordedAt,
    this.heightCm,
    this.weightKg,
    this.systolic,
    this.diastolic,
    this.pulseRateBpm,
    this.spo2Percent,
    this.temperatureC,
    this.isDiabetic,
    this.fastingSugarMgDl,
    this.ppbsMgDl,
    this.grbsMgDl,
    this.hba1cPercent,
    this.eyesight,
  });

  final String id;
  final DateTime recordedAt;
  final double? heightCm;
  final double? weightKg;
  final int? systolic;
  final int? diastolic;
  final int? pulseRateBpm;
  final int? spo2Percent;
  final double? temperatureC;
  final bool? isDiabetic;
  final double? fastingSugarMgDl;
  final double? ppbsMgDl;
  final double? grbsMgDl;
  final double? hba1cPercent;
  final String? eyesight;

  /// BMI for this entry only, if both height and weight were logged together.
  double? get bmi {
    if (heightCm == null || weightKg == null || heightCm == 0) return null;
    final m = heightCm! / 100;
    return weightKg! / (m * m);
  }

  bool get hasBloodPressure => systolic != null && diastolic != null;
}
