import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/family_health_providers.dart';

/// Per Information Design §7.3's Guest User Information table.
class AddGuestMemberScreen extends ConsumerStatefulWidget {
  const AddGuestMemberScreen({super.key});

  @override
  ConsumerState<AddGuestMemberScreen> createState() =>
      _AddGuestMemberScreenState();
}

class _AddGuestMemberScreenState extends ConsumerState<AddGuestMemberScreen> {
  final _name = TextEditingController();
  final _specialty = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _hospitalName = TextEditingController();
  final _hospitalAddress = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _specialty.dispose();
    _mobile.dispose();
    _email.dispose();
    _hospitalName.dispose();
    _hospitalAddress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add healthcare professional')),
      body: Padding(
        padding: const EdgeInsets.all(HBSpacing.xl),
        child: ListView(
          children: [
            Text(
              'Guests only see what you choose to share with them, and can message you.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: HBSpacing.lg),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _specialty,
              decoration: const InputDecoration(labelText: 'Specialty'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _mobile,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile number'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _hospitalName,
              decoration: const InputDecoration(labelText: 'Hospital name'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _hospitalAddress,
              decoration: const InputDecoration(labelText: 'Hospital address'),
            ),
            if (_error != null) ...[
              const SizedBox(height: HBSpacing.md),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: HBSpacing.xl),
            ElevatedButton(
              onPressed: _saving ? null : _onSave,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Add guest'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    if (_name.text.trim().isEmpty ||
        _specialty.text.trim().isEmpty ||
        _hospitalName.text.trim().isEmpty ||
        _hospitalAddress.text.trim().isEmpty) {
      setState(
        () => _error = 'Name, specialty and hospital details are required.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await ref
        .read(familyHealthControllerProvider.notifier)
        .addGuestMember(
          name: _name.text.trim(),
          specialty: _specialty.text.trim(),
          mobileNo: _mobile.text.trim().isEmpty ? null : _mobile.text.trim(),
          email: _email.text.trim().isEmpty ? null : _email.text.trim(),
          hospitalName: _hospitalName.text.trim(),
          hospitalAddress: _hospitalAddress.text.trim(),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}
