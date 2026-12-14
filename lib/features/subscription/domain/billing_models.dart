/// Placeholder payment method options matching the real product doc's
/// supported methods list. No real payment gateway is integrated.
enum PaymentMethod { creditCard, debitCard, upi, netBanking, payPal }

extension PaymentMethodLabel on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.creditCard => 'Credit Card',
    PaymentMethod.debitCard => 'Debit Card',
    PaymentMethod.upi => 'UPI',
    PaymentMethod.netBanking => 'Net Banking',
    PaymentMethod.payPal => 'PayPal',
  };
}

/// A single demo billing-history line item. Never a real transaction
/// record — there is no payment gateway wired up.
class BillingHistoryEntry {
  const BillingHistoryEntry({
    required this.id,
    required this.description,
    required this.date,
    required this.amountLabel,
    required this.status,
  });

  final String id;
  final String description;
  final DateTime date;

  /// A display string, not a real currency amount tied to any gateway
  /// (e.g. "Demo charge"), since no final pricing has been set.
  final String amountLabel;
  final String status;
}
