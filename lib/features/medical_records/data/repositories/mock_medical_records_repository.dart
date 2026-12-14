import 'dart:async';

import '../../domain/medical_record_models.dart';
import '../../domain/medical_records_repository.dart';

/// [DEMO DATA] In-memory implementation seeded with representative
/// records. OCR is simulated with timers rather than a real AI service
/// call: pending -> processing -> ready, over a few seconds.
class MockMedicalRecordsRepository implements MedicalRecordsRepository {
  MockMedicalRecordsRepository() {
    _records = [
      MedicalRecord(
        id: 'rec-1',
        type: MedicalRecordType.labReport,
        title: 'Complete Blood Count',
        recordDate: DateTime.now().subtract(const Duration(days: 20)),
        notes: 'Routine annual checkup panel.',
        tags: const ['routine', 'blood'],
        document: const AttachedDocument(
          id: 'doc-1',
          fileName: 'cbc_report.pdf',
        ),
      ),
      MedicalRecord(
        id: 'rec-2',
        type: MedicalRecordType.prescription,
        title: 'Antibiotic course - throat infection',
        recordDate: DateTime.now().subtract(const Duration(days: 45)),
        tags: const ['infection'],
        visitReference: const VisitReference(
          visitId: 'visit-demo-1',
          doctorName: 'Dr. Priya Sharma',
          hospitalName: 'Lakeview Hospital',
        ),
      ),
      MedicalRecord(
        id: 'rec-3',
        type: MedicalRecordType.scanOrImaging,
        title: 'Chest X-Ray',
        recordDate: DateTime.now().subtract(const Duration(days: 90)),
        document: const AttachedDocument(
          id: 'doc-3',
          fileName: 'chest_xray.jpg',
        ),
      ),
    ];
  }

  late List<MedicalRecord> _records;
  final Map<String, Timer> _ocrTimers = {};

  @override
  Future<List<MedicalRecord>> getRecords() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_records);
  }

  @override
  Future<MedicalRecord> addRecord(MedicalRecord record) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _records = [..._records, record];
    return record;
  }

  @override
  Future<MedicalRecord> updateRecord(MedicalRecord record) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _records = _records.map((r) => r.id == record.id ? record : r).toList();
    return record;
  }

  @override
  Future<void> deleteRecord(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _records = _records.where((r) => r.id != id).toList();
    _ocrTimers.remove(id)?.cancel();
  }

  @override
  Future<MedicalRecord> requestOcr(String recordId) async {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) {
      throw StateError('Record $recordId not found');
    }
    final record = _records[index];
    final doc = record.document;
    if (doc == null) {
      throw StateError(
        'Record $recordId has no attached document to extract text from',
      );
    }

    final pending = record.copyWith(
      document: doc.copyWith(ocrStatus: OcrStatus.pending),
    );
    _records[index] = pending;

    _ocrTimers[recordId]?.cancel();
    _ocrTimers[recordId] = Timer(const Duration(seconds: 1), () {
      final i = _records.indexWhere((r) => r.id == recordId);
      if (i == -1) return;
      final processing = _records[i].copyWith(
        document: _records[i].document!.copyWith(
          ocrStatus: OcrStatus.processing,
        ),
      );
      _records[i] = processing;

      _ocrTimers[recordId] = Timer(const Duration(seconds: 2), () {
        final j = _records.indexWhere((r) => r.id == recordId);
        if (j == -1) return;
        final ready = _records[j].copyWith(
          document: _records[j].document!.copyWith(
            ocrStatus: OcrStatus.ready,
            extractedText:
                '[DEMO OCR OUTPUT]\nThis is a simulated text extraction for '
                '"${_records[j].title}". A production build calls the Python '
                'AI service\'s OCR endpoint and stores the real extracted text.',
          ),
        );
        _records[j] = ready;
      });
    });

    return pending;
  }
}
