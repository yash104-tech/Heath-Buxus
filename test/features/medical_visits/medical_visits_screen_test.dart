import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/medical_visits/presentation/screens/medical_visits_screen.dart';

void main() {
  testWidgets('MedicalVisitsScreen renders seeded demo visits', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: MedicalVisitsScreen())),
    );

    // Initial loading state, then let the mock repository resolve.
    await tester.pumpAndSettle();

    expect(find.text('Medical Visits'), findsOneWidget);
    expect(find.text('Dr. Anjali Mehta · Cardiology'), findsOneWidget);
    expect(find.text('Dr. Rakesh Iyer · General Medicine'), findsOneWidget);
  });
}
