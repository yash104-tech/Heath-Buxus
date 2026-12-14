import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/family_health_providers.dart';

class AddSecondaryMemberScreen extends ConsumerStatefulWidget {
  const AddSecondaryMemberScreen({super.key});

  @override
  ConsumerState<AddSecondaryMemberScreen> createState() =>
      _AddSecondaryMemberScreenState();
}

class _AddSecondaryMemberScreenState
    extends ConsumerState<AddSecondaryMemberScreen> {
  final _name = TextEditingController();
  final _relationship = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _relationship.dispose();
    _mobile.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add family member')),
      body: Padding(
        padding: const EdgeInsets.all(HBSpacing.xl),
        child: ListView(
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _relationship,
              decoration: const InputDecoration(
                labelText: 'Relationship (e.g. Son, Wife)',
              ),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _mobile,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile number (optional)',
              ),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email (optional)'),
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
                  : const Text('Add member'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    if (_name.text.trim().isEmpty || _relationship.text.trim().isEmpty) {
      setState(() => _error = 'Name and relationship are required.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final upsellMessage = await ref
        .read(familyHealthControllerProvider.notifier)
        .addSecondaryMember(
          name: _name.text.trim(),
          relationship: _relationship.text.trim(),
          mobileNo: _mobile.text.trim().isEmpty ? null : _mobile.text.trim(),
          email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        );
    if (!mounted) return;
    if (upsellMessage != null) {
      setState(() {
        _saving = false;
        _error = upsellMessage;
      });
      return;
    }
    Navigator.of(context).pop();
  }
}
