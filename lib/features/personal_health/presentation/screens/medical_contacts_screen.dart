import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../application/personal_health_providers.dart';
import '../../domain/medical_contacts_models.dart';

/// Family doctor, preferred hospital and preferred doctors, per
/// Information Design §2.4. Uses a representative specialty list
/// ([SpecialtyCatalog.common]) rather than the full ~150-entry taxonomy.
class MedicalContactsScreen extends ConsumerWidget {
  const MedicalContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(medicalContactsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Medical Contacts')),
      body: HBAsyncValueView(
        value: contacts,
        onRetry: () => ref.invalidate(medicalContactsControllerProvider),
        data: (current) => _ContactsForm(current: current),
      ),
    );
  }
}

class _ContactsForm extends ConsumerStatefulWidget {
  const _ContactsForm({required this.current});
  final MedicalContacts current;

  @override
  ConsumerState<_ContactsForm> createState() => _ContactsFormState();
}

class _ContactsFormState extends ConsumerState<_ContactsForm> {
  late final TextEditingController _doctorName;
  late final TextEditingController _doctorContact;
  late final TextEditingController _hospitalName;
  late final TextEditingController _hospitalAddress;
  late List<DoctorContact> _preferredDoctors;

  @override
  void initState() {
    super.initState();
    _doctorName = TextEditingController(
      text: widget.current.familyDoctorName ?? '',
    );
    _doctorContact = TextEditingController(
      text: widget.current.familyDoctorContact ?? '',
    );
    _hospitalName = TextEditingController(
      text: widget.current.preferredHospitalName ?? '',
    );
    _hospitalAddress = TextEditingController(
      text: widget.current.preferredHospitalAddress ?? '',
    );
    _preferredDoctors = List.of(widget.current.preferredDoctors);
  }

  @override
  void dispose() {
    _doctorName.dispose();
    _doctorContact.dispose();
    _hospitalName.dispose();
    _hospitalAddress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(HBSpacing.lg),
      children: [
        Text('Family doctor', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: HBSpacing.sm),
        TextField(
          controller: _doctorName,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: HBSpacing.md),
        TextField(
          controller: _doctorContact,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Contact number'),
        ),
        const SizedBox(height: HBSpacing.xl),
        Text(
          'Preferred hospital',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: HBSpacing.sm),
        TextField(
          controller: _hospitalName,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: HBSpacing.md),
        TextField(
          controller: _hospitalAddress,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Address'),
        ),
        const SizedBox(height: HBSpacing.xl),
        Row(
          children: [
            Expanded(
              child: Text(
                'Preferred doctors',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: _addDoctor,
            ),
          ],
        ),
        ..._preferredDoctors.map(
          (d) => Card(
            child: ListTile(
              title: Text(d.name),
              subtitle: Text(
                '${d.specialty}${d.contactNo != null ? ' • ${d.contactNo}' : ''}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await showHBConfirmDialog(
                    context,
                    title: 'Remove doctor?',
                    message: 'Remove ${d.name} from preferred doctors.',
                    destructive: true,
                  );
                  if (ok) setState(() => _preferredDoctors.remove(d));
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: HBSpacing.xl),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  void _addDoctor() {
    final name = TextEditingController();
    final contact = TextEditingController();
    var specialty = SpecialtyCatalog.common.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: HBSpacing.lg,
            right: HBSpacing.lg,
            top: HBSpacing.lg,
            bottom: MediaQuery.of(context).viewInsets.bottom + HBSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add preferred doctor',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: HBSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: specialty,
                decoration: const InputDecoration(labelText: 'Specialty'),
                items: SpecialtyCatalog.common
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) =>
                    setSheetState(() => specialty = v ?? specialty),
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: contact,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Contact number'),
              ),
              const SizedBox(height: HBSpacing.lg),
              ElevatedButton(
                onPressed: () {
                  if (name.text.trim().isEmpty) return;
                  setState(() {
                    _preferredDoctors = [
                      ..._preferredDoctors,
                      DoctorContact(
                        id: 'doc-${DateTime.now().microsecondsSinceEpoch}',
                        name: name.text.trim(),
                        specialty: specialty,
                        contactNo: contact.text.trim().isEmpty
                            ? null
                            : contact.text.trim(),
                      ),
                    ];
                  });
                  Navigator.of(context).pop();
                },
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    ref
        .read(medicalContactsControllerProvider.notifier)
        .updateContacts(
          MedicalContacts(
            familyDoctorName: _doctorName.text.trim(),
            familyDoctorContact: _doctorContact.text.trim(),
            preferredHospitalName: _hospitalName.text.trim(),
            preferredHospitalAddress: _hospitalAddress.text.trim(),
            preferredDoctors: _preferredDoctors,
          ),
        );
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved')));
  }
}
