import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/medications/presentation/screens/medications_screen.dart';

void main() {
  testWidgets('MedicationsScreen shows seeded demo medications', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: MedicationsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Metformin'), findsWidgets);
    expect(find.text('Cetirizine'), findsWidgets);
  });
}
