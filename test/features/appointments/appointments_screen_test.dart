import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/appointments/presentation/screens/appointments_screen.dart';

void main() {
  testWidgets('AppointmentsScreen renders seeded demo appointments', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AppointmentsScreen())),
    );

    await tester.pumpAndSettle();

    expect(find.text('Appointments'), findsOneWidget);
    expect(find.text('Dr. Sunita Rao · Dermatology'), findsOneWidget);
    expect(find.text('Dr. Vikram Shah · Orthopedics'), findsOneWidget);
  });
}
