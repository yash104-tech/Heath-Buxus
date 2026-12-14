import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Per the HLD's Free vs Paid Subscription For Cloud feature list:
/// OCR, more than one extra family member, unlimited cloud storage, and
/// cross-device sync are paid-only. Free users still get full local
/// visits/records/reminders/PDF export.
enum SubscriptionPlan { free, cloud }

class SubscriptionState {
  const SubscriptionState({required this.plan, this.extraFamilySlotsUsed = 0});

  final SubscriptionPlan plan;
  final int extraFamilySlotsUsed;

  static const int freeFamilySlots = 0;
  static const int cloudFamilySlots = 5;

  bool get isCloud => plan == SubscriptionPlan.cloud;
  bool get canUseOcr => isCloud;
  bool get canUseCrossDeviceSync => isCloud;
  bool get hasUnlimitedCloudStorage => isCloud;

  int get maxFamilySlots => isCloud ? cloudFamilySlots : freeFamilySlots;
  bool get canAddFamilyMember => extraFamilySlotsUsed < maxFamilySlots;
}

/// [DEMO DATA] Replace with a repository reading real billing state once
/// a payment gateway is integrated (see subscription feature).
final subscriptionStateProvider = StateProvider<SubscriptionState>((ref) {
  return const SubscriptionState(plan: SubscriptionPlan.free);
});
