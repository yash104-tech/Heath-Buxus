import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/immunizations/presentation/screens/immunizations_screen.dart';

void main() {
  testWidgets(
    'ImmunizationsScreen shows seeded demo records and upcoming section',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: ImmunizationsScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Upcoming reminders'), findsOneWidget);
      expect(find.text('All records'), findsOneWidget);
      expect(find.textContaining('Covishield'), findsWidgets);
    },
  );
}
