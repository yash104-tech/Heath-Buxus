import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';

/// Multi-step account-deletion REQUEST flow. This is a demo flow only:
/// no account or data is actually deleted in this build, since there is
/// no backend to delete it from. The in-app copy says this explicitly.
class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  bool _requested = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delete account')),
      body: Padding(
        padding: const EdgeInsets.all(HBSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(HBSpacing.md),
              decoration: BoxDecoration(
                color: HBColors.danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Deleting your account removes your profile, health records, and '
                'family connections. This cannot be undone once processed.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: HBColors.danger),
              ),
            ),
            const SizedBox(height: HBSpacing.xl),
            if (!_requested)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: HBColors.danger,
                ),
                onPressed: _onRequestDeletion,
                child: const Text('Request account deletion'),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(HBSpacing.lg),
                  child: Text(
                    'Your deletion request has been noted.\n\n'
                    'This is a demo flow — no account or data is actually deleted in '
                    'this build.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _onRequestDeletion() async {
    final confirmed = await showHBConfirmDialog(
      context,
      title: 'Delete your account?',
      message:
          'This will request deletion of your profile and all associated '
          'health data. This action cannot be undone once processed.',
      confirmLabel: 'Request deletion',
      destructive: true,
    );
    if (confirmed && mounted) {
      setState(() => _requested = true);
    }
  }
}
