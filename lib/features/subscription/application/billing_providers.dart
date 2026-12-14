import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/billing_models.dart';

/// [DEMO DATA] Seeded billing history. Replace with a real repository
/// once a payment gateway exists — these are not real transactions.
final billingHistoryProvider = Provider<List<BillingHistoryEntry>>((ref) {
  final now = DateTime.now();
  return [
    BillingHistoryEntry(
      id: 'demo-bill-1',
      description: 'Cloud plan — monthly',
      date: DateTime(now.year, now.month - 1, 5),
      amountLabel: 'Demo charge',
      status: 'Paid (demo)',
    ),
    BillingHistoryEntry(
      id: 'demo-bill-2',
      description: 'Cloud plan — monthly',
      date: DateTime(now.year, now.month - 2, 5),
      amountLabel: 'Demo charge',
      status: 'Paid (demo)',
    ),
    BillingHistoryEntry(
      id: 'demo-bill-3',
      description: 'Cloud plan — monthly',
      date: DateTime(now.year, now.month - 3, 5),
      amountLabel: 'Demo charge',
      status: 'Paid (demo)',
    ),
  ];
});
