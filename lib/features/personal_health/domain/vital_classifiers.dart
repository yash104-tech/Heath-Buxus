import '../../../core/widgets/status_indicator.dart';

/// Rough, demo-grade classification of clinical values into a visual
/// severity level, per the ranges quoted in Information Design §2.2.
/// This exists purely to color a chip in the UI — it is NOT medical
/// advice, is not personalized, and must never be presented as a
/// diagnosis or clinical recommendation. Real thresholds should be
/// supplied/validated by a clinician before this app is used in
/// production.
abstract final class VitalClassifiers {
  static (String label, HBStatusLevel level) bmi(double bmi) {
    if (bmi < 18.5) return ('Underweight', HBStatusLevel.caution);
    if (bmi < 25) return ('Healthy', HBStatusLevel.normal);
    if (bmi < 30) return ('Overweight', HBStatusLevel.caution);
    return ('Obese', HBStatusLevel.alert);
  }

  static (String label, HBStatusLevel level) bloodPressure(
    int systolic,
    int diastolic,
  ) {
    if (systolic >= 180 || diastolic >= 120) {
      return ('Hypertensive crisis', HBStatusLevel.alert);
    }
    if (systolic >= 140 || diastolic >= 90) {
      return ('High (Stage 2)', HBStatusLevel.alert);
    }
    if (systolic >= 130 || diastolic >= 80) {
      return ('High (Stage 1)', HBStatusLevel.caution);
    }
    if (systolic >= 120) {
      return ('Elevated', HBStatusLevel.caution);
    }
    return ('Normal', HBStatusLevel.normal);
  }

  static (String label, HBStatusLevel level) spo2(int percent) {
    if (percent >= 95) return ('Normal', HBStatusLevel.normal);
    if (percent >= 88) return ('Low', HBStatusLevel.caution);
    return ('Very low', HBStatusLevel.alert);
  }

  static (String label, HBStatusLevel level) fastingGlucose(double mgDl) {
    if (mgDl < 70) return ('Low', HBStatusLevel.caution);
    if (mgDl <= 99) return ('Normal', HBStatusLevel.normal);
    if (mgDl <= 125) return ('Elevated', HBStatusLevel.caution);
    return ('High', HBStatusLevel.alert);
  }

  static (String label, HBStatusLevel level) temperature(double celsius) {
    if (celsius < 35) return ('Low', HBStatusLevel.alert);
    if (celsius <= 37.5) return ('Normal', HBStatusLevel.normal);
    if (celsius <= 38.3) return ('Mild fever', HBStatusLevel.caution);
    return ('High fever', HBStatusLevel.alert);
  }
}
