import '../../domain/body_map_models.dart';
import '../../domain/body_map_repository.dart';

/// [DEMO DATA] Static stand-in for data that would really be derived
/// from Medical Records (confirmed history) and Preventive Care's
/// recommendation engine (recommended tests). Kept deliberately separate
/// from those modules' own repositories so each module stays independent
/// in this pass; a later integration can have this repository compose
/// both instead of hardcoding entries.
class MockBodyMapRepository implements BodyMapRepository {
  @override
  Future<List<BodyMapEntry>> getEntries(BodyMapViewMode mode) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return mode == BodyMapViewMode.medicalHistory ? _history : _recommended;
  }

  static final _history = [
    BodyMapEntry(
      id: 'h1',
      region: BodyRegion.chest,
      mode: BodyMapViewMode.medicalHistory,
      title: 'Cardiac arrest',
      detail: 'Recorded from an uploaded discharge summary.',
      date: DateTime(2020, 12, 10),
      isConfirmed: true,
    ),
    BodyMapEntry(
      id: 'h2',
      region: BodyRegion.chest,
      mode: BodyMapViewMode.medicalHistory,
      title: 'Bradycardia',
      detail: 'Noted during a routine ECG.',
      date: DateTime(2021, 5, 15),
      isConfirmed: true,
    ),
    BodyMapEntry(
      id: 'h3',
      region: BodyRegion.leftLeg,
      mode: BodyMapViewMode.medicalHistory,
      title: 'Knee sprain',
      detail: 'Self-reported, no imaging on file.',
      date: DateTime(2022, 3, 2),
      isConfirmed: true,
    ),
  ];

  static final _recommended = [
    const BodyMapEntry(
      id: 'r1',
      region: BodyRegion.chest,
      mode: BodyMapViewMode.recommendedTests,
      title: 'Screening for coronary heart disease',
      detail: 'Suggested once a year, based on general age/gender guidance.',
      isConfirmed: false,
    ),
    const BodyMapEntry(
      id: 'r2',
      region: BodyRegion.chest,
      mode: BodyMapViewMode.recommendedTests,
      title: 'Cholesterol testing',
      detail: 'Suggested once every 5 years.',
      isConfirmed: false,
    ),
    const BodyMapEntry(
      id: 'r3',
      region: BodyRegion.abdomen,
      mode: BodyMapViewMode.recommendedTests,
      title: 'Blood test (diabetes, liver, thyroid)',
      detail:
          'Suggested once every 3 months if monitoring an existing condition.',
      isConfirmed: false,
    ),
    const BodyMapEntry(
      id: 'r4',
      region: BodyRegion.head,
      mode: BodyMapViewMode.recommendedTests,
      title: 'Vision and hearing check',
      detail: 'Suggested annually from age 50+.',
      isConfirmed: false,
    ),
  ];
}
