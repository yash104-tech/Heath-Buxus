import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/insurance/presentation/screens/insurance_screen.dart';

void main() {
  testWidgets(
    'InsuranceScreen shows seeded demo policies with expiry status chips',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: InsuranceScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Star Health Insurance'), findsOneWidget);
      expect(find.textContaining('Expired'), findsOneWidget);
    },
  );
}
