import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../domain/billing_models.dart';

/// A clearly labeled, non-functional checkout step. No payment gateway
/// is integrated and no real charge is ever made here — this exists so
/// the upgrade flow can be exercised end-to-end in the UI without
/// fabricating a real transaction.
class DemoCheckoutScreen extends StatefulWidget {
  const DemoCheckoutScreen({super.key});

  @override
  State<DemoCheckoutScreen> createState() => _DemoCheckoutScreenState();
}

class _DemoCheckoutScreenState extends State<DemoCheckoutScreen> {
  PaymentMethod _method = PaymentMethod.upi;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(HBSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(HBSpacing.md),
              decoration: BoxDecoration(
                color: HBColors.amber500.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: HBColors.amber500),
                  const SizedBox(width: HBSpacing.sm),
                  Expanded(
                    child: Text(
                      'Demo checkout — no real payment is processed. No card or bank '
                      'details are collected or sent anywhere.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: HBColors.amber500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HBSpacing.xl),
            Text('Choose a payment method', style: theme.textTheme.titleMedium),
            const SizedBox(height: HBSpacing.sm),
            ...PaymentMethod.values.map(
              (m) => RadioListTile<PaymentMethod>(
                contentPadding: EdgeInsets.zero,
                value: m,
                groupValue: _method,
                title: Text(m.label),
                onChanged: (v) => setState(() => _method = v!),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _submitting ? null : _confirm,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Confirm (demo)'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }
}
