/// Tappable regions on the simplified body silhouette.
enum BodyRegion { head, chest, abdomen, leftArm, rightArm, leftLeg, rightLeg }

extension BodyRegionLabel on BodyRegion {
  String get label => switch (this) {
    BodyRegion.head => 'Head',
    BodyRegion.chest => 'Chest / Heart',
    BodyRegion.abdomen => 'Abdomen',
    BodyRegion.leftArm => 'Left arm',
    BodyRegion.rightArm => 'Right arm',
    BodyRegion.leftLeg => 'Left leg',
    BodyRegion.rightLeg => 'Right leg',
  };
}

enum BodyMapViewMode { medicalHistory, recommendedTests }

/// One marker's worth of content for a region, in one view mode.
///
/// [isConfirmed] distinguishes facts the user has entered/confirmed
/// (e.g. a diagnosis from an uploaded report) from general guidance
/// content (e.g. "people your age are often advised to screen for X").
/// This distinction must stay visible in the UI — confirmed history and
/// general guidance are never presented as the same kind of thing.
class BodyMapEntry {
  const BodyMapEntry({
    required this.id,
    required this.region,
    required this.mode,
    required this.title,
    required this.detail,
    this.date,
    required this.isConfirmed,
  });

  final String id;
  final BodyRegion region;
  final BodyMapViewMode mode;
  final String title;
  final String detail;
  final DateTime? date;

  /// True for user-confirmed medical history facts; false for
  /// general/AI-adjacent guidance (e.g. recommended-tests entries).
  final bool isConfirmed;
}
