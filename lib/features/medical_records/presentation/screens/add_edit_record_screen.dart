import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/medical_records_providers.dart';
import '../../domain/medical_record_models.dart';

/// Add a new record, or edit an existing one when [existing] is passed.
class AddEditRecordScreen extends ConsumerStatefulWidget {
  const AddEditRecordScreen({super.key, this.existing});
  final MedicalRecord? existing;

  @override
  ConsumerState<AddEditRecordScreen> createState() =>
      _AddEditRecordScreenState();
}

class _AddEditRecordScreenState extends ConsumerState<AddEditRecordScreen> {
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late final TextEditingController _tags;
  late final TextEditingController _visitDoctor;
  late final TextEditingController _visitHospital;
  late MedicalRecordType _type;
  late DateTime _recordDate;
  AttachedDocument? _document;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _tags = TextEditingController(text: e?.tags.join(', ') ?? '');
    _visitDoctor = TextEditingController(
      text: e?.visitReference?.doctorName ?? '',
    );
    _visitHospital = TextEditingController(
      text: e?.visitReference?.hospitalName ?? '',
    );
    _type = e?.type ?? MedicalRecordType.labReport;
    _recordDate = e?.recordDate ?? DateTime.now();
    _document = e?.document;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _tags.dispose();
    _visitDoctor.dispose();
    _visitHospital.dispose();
    super.dispose();
  }

  Future<void> _pickDocument() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      setState(() {
        _document = AttachedDocument(
          id: _document?.id ?? 'doc-${DateTime.now().microsecondsSinceEpoch}',
          fileName: picked.name,
          localPath: picked.path,
        );
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not access the image picker on this device.'),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _recordDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _recordDate = picked);
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title is required')));
      return;
    }
    setState(() => _saving = true);

    final tags = _tags.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    final visitRef =
        (_visitDoctor.text.trim().isEmpty && _visitHospital.text.trim().isEmpty)
        ? null
        : VisitReference(
            visitId:
                widget.existing?.visitReference?.visitId ??
                'visit-${DateTime.now().microsecondsSinceEpoch}',
            doctorName: _visitDoctor.text.trim().isEmpty
                ? null
                : _visitDoctor.text.trim(),
            hospitalName: _visitHospital.text.trim().isEmpty
                ? null
                : _visitHospital.text.trim(),
          );

    final record = MedicalRecord(
      id: widget.existing?.id ?? 'rec-${DateTime.now().microsecondsSinceEpoch}',
      type: _type,
      title: _title.text.trim(),
      recordDate: _recordDate,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      tags: tags,
      document: _document,
      visitReference: visitRef,
    );

    final controller = ref.read(medicalRecordsControllerProvider.notifier);
    if (_isEditing) {
      await controller.updateRecord(record);
    } else {
      await controller.add(record);
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Record' : 'Add Record')),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          DropdownButtonFormField<MedicalRecordType>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Record type'),
            items: MedicalRecordType.values
                .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                .toList(),
            onChanged: (v) => setState(() => _type = v ?? _type),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: HBSpacing.md),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Record date'),
            subtitle: Text(formatRecordDate(_recordDate)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: _pickDate,
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _tags,
            decoration: const InputDecoration(
              labelText: 'Tags, comma separated (optional)',
            ),
          ),
          const SizedBox(height: HBSpacing.xl),
          Text(
            'Linked visit (optional)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: HBSpacing.sm),
          TextField(
            controller: _visitDoctor,
            decoration: const InputDecoration(labelText: 'Doctor name'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _visitHospital,
            decoration: const InputDecoration(labelText: 'Hospital name'),
          ),
          const SizedBox(height: HBSpacing.xl),
          Text(
            'Attached document (optional)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: HBSpacing.sm),
          if (_document != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text(_document!.fileName),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _document = null),
                ),
              ),
            )
          else
            OutlinedButton.icon(
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Attach image'),
              onPressed: _pickDocument,
            ),
          const SizedBox(height: HBSpacing.xxl),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
    );
  }
}
