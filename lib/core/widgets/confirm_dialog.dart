import 'package:flutter/material.dart';

import '../../app/theme/color_tokens.dart';
import '../../app/theme/spacing_tokens.dart';

/// Standard confirmation dialog for destructive or significant actions
/// (delete a record, remove a family member, cancel an appointment).
/// Returns true if the user confirmed. Leads with a tinted icon badge
/// so destructive actions read as destructive at a glance.
Future<bool> showHBConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final color = destructive ? HBColors.danger : HBColors.primary;
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: HBMotion.fast,
    pageBuilder: (context, _, _) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return Transform.scale(
        scale: 0.9 + (0.1 * curved.value).clamp(0, 0.1),
        child: Opacity(
          opacity: animation.value.clamp(0, 1),
          child: AlertDialog(
            icon: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                destructive ? Icons.delete_outline_rounded : Icons.help_outline_rounded,
                color: color,
                size: 26,
              ),
            ),
            title: Text(title, textAlign: TextAlign.center),
            content: Text(message, textAlign: TextAlign.center),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: color),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirmLabel),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
