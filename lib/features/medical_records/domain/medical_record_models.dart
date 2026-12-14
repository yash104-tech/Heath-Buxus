const List<String> _monthAbbrev = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a date as "Jan 5, 2026" without pulling in `intl`.
String formatRecordDate(DateTime date) {
  return '${_monthAbbrev[date.month - 1]} ${date.day}, ${date.year}';
}

/// Types of medical record a user can store, per Information Design §2.5.
enum MedicalRecordType {
  labReport,
  prescription,
  dischargeSummary,
  scanOrImaging,
  vaccinationCertificate,
  insuranceDocument,
  other,
}

extension MedicalRecordTypeLabel on MedicalRecordType {
  String get label {
    switch (this) {
      case MedicalRecordType.labReport:
        return 'Lab Report';
      case MedicalRecordType.prescription:
        return 'Prescription';
      case MedicalRecordType.dischargeSummary:
        return 'Discharge Summary';
      case MedicalRecordType.scanOrImaging:
        return 'Scan / Imaging';
      case MedicalRecordType.vaccinationCertificate:
        return 'Vaccination Certificate';
      case MedicalRecordType.insuranceDocument:
        return 'Insurance Document';
      case MedicalRecordType.other:
        return 'Other';
    }
  }
}

/// Status of the (paid-tier) OCR text-extraction pipeline for a record's
/// attached document. Free-tier users never leave [notRequested].
enum OcrStatus { notRequested, pending, processing, ready, failed }

/// A document image/PDF attached to a record. In production this points
/// at an encrypted object in cloud storage (AWS S3) or on-device storage;
/// here [localPath] is a demo placeholder.
class AttachedDocument {
  const AttachedDocument({
    required this.id,
    required this.fileName,
    this.localPath,
    this.ocrStatus = OcrStatus.notRequested,
    this.extractedText,
  });

  final String id;
  final String fileName;
  final String? localPath;
  final OcrStatus ocrStatus;
  final String? extractedText;

  AttachedDocument copyWith({
    String? fileName,
    String? localPath,
    OcrStatus? ocrStatus,
    String? extractedText,
  }) {
    return AttachedDocument(
      id: id,
      fileName: fileName ?? this.fileName,
      localPath: localPath ?? this.localPath,
      ocrStatus: ocrStatus ?? this.ocrStatus,
      extractedText: extractedText ?? this.extractedText,
    );
  }
}

/// Optional link back to the medical visit this record was generated
/// from (Medical Visits module). Kept as plain ids rather than an object
/// reference so this module has no compile-time dependency on that one.
class VisitReference {
  const VisitReference({
    required this.visitId,
    this.doctorName,
    this.hospitalName,
  });

  final String visitId;
  final String? doctorName;
  final String? hospitalName;
}

class MedicalRecord {
  const MedicalRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.recordDate,
    this.notes,
    this.tags = const [],
    this.document,
    this.visitReference,
  });

  final String id;
  final MedicalRecordType type;
  final String title;
  final DateTime recordDate;
  final String? notes;
  final List<String> tags;
  final AttachedDocument? document;
  final VisitReference? visitReference;

  MedicalRecord copyWith({
    MedicalRecordType? type,
    String? title,
    DateTime? recordDate,
    String? notes,
    List<String>? tags,
    AttachedDocument? document,
    VisitReference? visitReference,
  }) {
    return MedicalRecord(
      id: id,
      type: type ?? this.type,
      title: title ?? this.title,
      recordDate: recordDate ?? this.recordDate,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      document: document ?? this.document,
      visitReference: visitReference ?? this.visitReference,
    );
  }
}
