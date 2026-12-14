import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/subscription/presentation/screens/subscription_screen.dart';

void main() {
  // The plans + billing history content is taller than the default test
  // surface; a tall surface avoids culling off-screen items.
  Future<void> useTallSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets('SubscriptionScreen shows both plans and billing history', (
    tester,
  ) async {
    await useTallSurface(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SubscriptionScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Free'), findsOneWidget);
    expect(find.text('Cloud'), findsOneWidget);
    expect(find.text('Upgrade to Cloud'), findsOneWidget);
    expect(
      find.textContaining('No real payment gateway is connected'),
      findsOneWidget,
    );
  });
}
