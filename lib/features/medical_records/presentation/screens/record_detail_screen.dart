import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../shared/services/subscription_service.dart';
import '../../application/medical_records_providers.dart';
import '../../domain/medical_record_models.dart';
import 'add_edit_record_screen.dart';

class RecordDetailScreen extends ConsumerStatefulWidget {
  const RecordDetailScreen({super.key, required this.recordId});
  final String recordId;

  @override
  ConsumerState<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends ConsumerState<RecordDetailScreen> {
  Timer? _pollTimer;

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  MedicalRecord? _findRecord(List<MedicalRecord> records) {
    for (final r in records) {
      if (r.id == widget.recordId) return r;
    }
    return null;
  }

  void _pollWhilePending(OcrStatus status) {
    _pollTimer?.cancel();
    if (status == OcrStatus.pending || status == OcrStatus.processing) {
      _pollTimer = Timer(const Duration(milliseconds: 800), () {
        ref.read(medicalRecordsControllerProvider.notifier).refresh();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(medicalRecordsControllerProvider);
    final subscription = ref.watch(subscriptionStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Details'),
        actions: [
          if (_findRecord(recordsAsync.valueOrNull ?? const []) != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                final record = _findRecord(
                  recordsAsync.valueOrNull ?? const [],
                )!;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddEditRecordScreen(existing: record),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showHBConfirmDialog(
                context,
                title: 'Delete record?',
                message: 'This permanently removes the record and its attached document.',
                destructive: true,
              );
              if (ok) {
                await ref
                    .read(medicalRecordsControllerProvider.notifier)
                    .delete(widget.recordId);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: recordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load record: $e')),
        data: (records) {
          final record = _findRecord(records);
          if (record == null) {
            return const Center(child: Text('This record no longer exists.'));
          }
          _pollWhilePending(
            record.document?.ocrStatus ?? OcrStatus.notRequested,
          );

          return ListView(
            padding: const EdgeInsets.all(HBSpacing.lg),
            children: [
              Text(
                record.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: HBSpacing.xs),
              Text(
                '${record.type.label} • ${formatRecordDate(record.recordDate)}',
              ),
              const SizedBox(height: HBSpacing.lg),
              if (record.notes != null && record.notes!.isNotEmpty)
                HBSectionCard(title: 'Notes', child: Text(record.notes!)),
              if (record.notes != null && record.notes!.isNotEmpty)
                const SizedBox(height: HBSpacing.lg),
              if (record.visitReference != null) ...[
                HBSectionCard(
                  title: 'Linked Visit',
                  child: Text(
                    [
                      if (record.visitReference!.doctorName != null)
                        record.visitReference!.doctorName,
                      if (record.visitReference!.hospitalName != null)
                        record.visitReference!.hospitalName,
                    ].whereType<String>().join(' • '),
                  ),
                ),
                const SizedBox(height: HBSpacing.lg),
              ],
              if (record.tags.isNotEmpty) ...[
                Wrap(
                  spacing: HBSpacing.sm,
                  children: record.tags
                      .map((t) => Chip(label: Text(t)))
                      .toList(),
                ),
                const SizedBox(height: HBSpacing.lg),
              ],
              if (record.document != null)
                _DocumentSection(
                  record: record,
                  canUseOcr: subscription.canUseOcr,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DocumentSection extends ConsumerWidget {
  const _DocumentSection({required this.record, required this.canUseOcr});
  final MedicalRecord record;
  final bool canUseOcr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = record.document!;
    return HBSectionCard(
      title: 'Attached Document',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.insert_drive_file_outlined),
              const SizedBox(width: HBSpacing.sm),
              Expanded(child: Text(doc.fileName)),
            ],
          ),
          const SizedBox(height: HBSpacing.md),
          if (!canUseOcr)
            Container(
              padding: const EdgeInsets.all(HBSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome_outlined),
                  SizedBox(width: HBSpacing.sm),
                  Expanded(
                    child: Text(
                      'Text extraction (OCR) is a Cloud plan feature. Upgrade to '
                      'search inside your documents automatically.',
                    ),
                  ),
                ],
              ),
            )
          else
            _OcrControl(record: record),
        ],
      ),
    );
  }
}

class _OcrControl extends ConsumerWidget {
  const _OcrControl({required this.record});
  final MedicalRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = record.document!.ocrStatus;
    switch (status) {
      case OcrStatus.notRequested:
        return ElevatedButton.icon(
          icon: const Icon(Icons.text_snippet_outlined),
          label: const Text('Extract text (OCR)'),
          onPressed: () => ref
              .read(medicalRecordsControllerProvider.notifier)
              .requestOcr(record.id),
        );
      case OcrStatus.pending:
        return const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: HBSpacing.sm),
            Text('Queued for extraction…'),
          ],
        );
      case OcrStatus.processing:
        return const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: HBSpacing.sm),
            Text('Extracting text…'),
          ],
        );
      case OcrStatus.ready:
        return Text(record.document!.extractedText ?? '');
      case OcrStatus.failed:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Extraction failed.'),
            TextButton(
              onPressed: () => ref
                  .read(medicalRecordsControllerProvider.notifier)
                  .requestOcr(record.id),
              child: const Text('Try again'),
            ),
          ],
        );
    }
  }
}
