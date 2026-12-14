import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/healthcare_network/presentation/screens/provider_discovery_screen.dart';

void main() {
  testWidgets('shows sample-data banner and seeded providers', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ProviderDiscoveryScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Sample listing for UI preview'), findsWidgets);
    expect(find.text('Sample City General Hospital'), findsOneWidget);
  });
}
