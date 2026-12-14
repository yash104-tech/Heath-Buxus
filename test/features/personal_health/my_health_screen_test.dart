import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/personal_health/presentation/screens/add_vitals_screen.dart';
import 'package:health_buxus/features/personal_health/presentation/screens/conditions_screen.dart';
import 'package:health_buxus/features/personal_health/presentation/screens/medical_contacts_screen.dart';
import 'package:health_buxus/features/personal_health/presentation/screens/my_health_screen.dart';
import 'package:health_buxus/features/personal_health/presentation/screens/personal_details_screen.dart';

void main() {
  Widget wrap(Widget child) {
    return ProviderScope(child: MaterialApp(home: child));
  }

  // The screen's content is taller than the default test surface; a tall
  // surface avoids culling off-screen list items the tests look for.
  Future<void> useTallSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets(
    'MyHealthScreen shows personal details, vitals and section cards',
    (tester) async {
      await useTallSurface(tester);
      await tester.pumpWidget(wrap(const MyHealthScreen()));
      await tester.pumpAndSettle();

      expect(find.text('My Health'), findsOneWidget);
      expect(find.text('Personal Details'), findsOneWidget);
      expect(find.text('Clinical Vitals'), findsOneWidget);
      expect(
        find.text('Conditions, History, Allergies & Habits'),
        findsOneWidget,
      );
      expect(find.text('Medical Contacts'), findsOneWidget);
      expect(find.text('Immunizations'), findsOneWidget);
    },
  );

  testWidgets('Tapping Personal Details navigates to PersonalDetailsScreen', (
    tester,
  ) async {
    await useTallSurface(tester);
    await tester.pumpWidget(wrap(const MyHealthScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Personal Details'));
    await tester.pumpAndSettle();

    expect(find.byType(PersonalDetailsScreen), findsOneWidget);
  });

  testWidgets(
    'Tapping Conditions card navigates to ConditionsScreen with tabs',
    (tester) async {
      await useTallSurface(tester);
      await tester.pumpWidget(wrap(const MyHealthScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Conditions, History, Allergies & Habits'));
      await tester.pumpAndSettle();

      expect(find.byType(ConditionsScreen), findsOneWidget);
      expect(find.text('Conditions'), findsWidgets);
    },
  );

  testWidgets(
    'Tapping Medical Contacts navigates and shows family doctor field',
    (tester) async {
      await useTallSurface(tester);
      await tester.pumpWidget(wrap(const MyHealthScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Medical Contacts'));
      await tester.pumpAndSettle();

      expect(find.byType(MedicalContactsScreen), findsOneWidget);
      expect(find.text('Family doctor'), findsOneWidget);
    },
  );

  testWidgets('Add vitals button opens AddVitalsScreen', (tester) async {
    await useTallSurface(tester);
    await tester.pumpWidget(wrap(const MyHealthScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();

    expect(find.byType(AddVitalsScreen), findsOneWidget);
  });
}
