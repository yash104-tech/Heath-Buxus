import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/family_health/presentation/screens/family_health_screen.dart';

void main() {
  testWidgets('FamilyHealthScreen renders seeded demo members', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: FamilyHealthScreen())),
    );

    // Let the mock repository's Future.delayed calls resolve.
    await tester.pumpAndSettle();

    expect(find.text('Priya Narayan'), findsOneWidget);
    expect(find.text('Dr. Kavita Rao'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
  });
}
