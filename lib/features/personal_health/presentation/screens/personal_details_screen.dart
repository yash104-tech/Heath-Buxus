import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../shared/models/health_profile.dart';
import '../../../../shared/services/profile_service.dart';

/// Editable view of the non-clinical personal details from Information
/// Design §2.1 that aren't already collected during onboarding (name,
/// DOB, gender are edited there; this screen covers the rest).
class PersonalDetailsScreen extends ConsumerStatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  ConsumerState<PersonalDetailsScreen> createState() =>
      _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends ConsumerState<PersonalDetailsScreen> {
  late final TextEditingController _emergencyContact;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _childrenCount;
  MaritalStatus? _maritalStatus;
  BloodGroup? _bloodGroup;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentProfileProvider);
    _emergencyContact = TextEditingController(
      text: profile.emergencyContact ?? '',
    );
    _email = TextEditingController(text: profile.email ?? '');
    _address = TextEditingController(text: profile.address ?? '');
    _childrenCount = TextEditingController(
      text: profile.childrenCount.toString(),
    );
    _maritalStatus = profile.maritalStatus;
    _bloodGroup = profile.bloodGroup;
  }

  @override
  void dispose() {
    _emergencyContact.dispose();
    _email.dispose();
    _address.dispose();
    _childrenCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Details'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          Text(
            profile.fullName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            [
              if (profile.age != null) '${profile.age} years',
              if (profile.gender != null) profile.gender!.name,
            ].join(' • '),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: HBSpacing.lg),
          TextField(
            controller: _emergencyContact,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Emergency contact number',
            ),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email address'),
          ),
          const SizedBox(height: HBSpacing.md),
          DropdownButtonFormField<BloodGroup>(
            initialValue: _bloodGroup,
            decoration: const InputDecoration(labelText: 'Blood group'),
            items: BloodGroup.values
                .map((b) => DropdownMenuItem(value: b, child: Text(b.label)))
                .toList(),
            onChanged: (v) => setState(() => _bloodGroup = v),
          ),
          const SizedBox(height: HBSpacing.md),
          DropdownButtonFormField<MaritalStatus>(
            initialValue: _maritalStatus,
            decoration: const InputDecoration(labelText: 'Marital status'),
            items: const [
              DropdownMenuItem(
                value: MaritalStatus.married,
                child: Text('Married'),
              ),
              DropdownMenuItem(
                value: MaritalStatus.unmarried,
                child: Text('Unmarried'),
              ),
            ],
            onChanged: (v) => setState(() => _maritalStatus = v),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _childrenCount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Number of children'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _address,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Address'),
          ),
        ],
      ),
    );
  }

  void _save() {
    ref
        .read(currentProfileProvider.notifier)
        .update(
          (p) => p.copyWith(
            emergencyContact: _emergencyContact.text.trim(),
            email: _email.text.trim(),
            address: _address.text.trim(),
            childrenCount:
                int.tryParse(_childrenCount.text.trim()) ?? p.childrenCount,
            maritalStatus: _maritalStatus,
            bloodGroup: _bloodGroup,
          ),
        );
    Navigator.of(context).pop();
  }
}
