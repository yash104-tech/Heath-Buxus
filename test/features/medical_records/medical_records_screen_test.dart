import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/medical_records/presentation/screens/add_edit_record_screen.dart';
import 'package:health_buxus/features/medical_records/presentation/screens/medical_records_screen.dart';
import 'package:health_buxus/features/medical_records/presentation/screens/record_detail_screen.dart';

void main() {
  Widget wrap(Widget child) {
    return ProviderScope(child: MaterialApp(home: child));
  }

  testWidgets('MedicalRecordsScreen lists seeded demo records', (tester) async {
    await tester.pumpWidget(wrap(const MedicalRecordsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Medical Records'), findsOneWidget);
    expect(find.text('Complete Blood Count'), findsOneWidget);
    expect(find.text('Chest X-Ray'), findsOneWidget);
  });

  testWidgets('Search filters the list by title', (tester) async {
    await tester.pumpWidget(wrap(const MedicalRecordsScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'chest');
    await tester.pumpAndSettle();

    expect(find.text('Chest X-Ray'), findsOneWidget);
    expect(find.text('Complete Blood Count'), findsNothing);
  });

  testWidgets('Type filter chip narrows the list', (tester) async {
    await tester.pumpWidget(wrap(const MedicalRecordsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Prescription'));
    await tester.pumpAndSettle();

    expect(find.text('Antibiotic course - throat infection'), findsOneWidget);
    expect(find.text('Chest X-Ray'), findsNothing);
  });

  testWidgets('Tapping a record opens its detail screen', (tester) async {
    await tester.pumpWidget(wrap(const MedicalRecordsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Complete Blood Count'));
    await tester.pumpAndSettle();

    expect(find.byType(RecordDetailScreen), findsOneWidget);
    expect(find.text('Record Details'), findsOneWidget);
  });

  testWidgets('FAB opens AddEditRecordScreen for adding a new record', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const MedicalRecordsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(AddEditRecordScreen), findsOneWidget);
    expect(find.text('Add Record'), findsOneWidget);
  });

  testWidgets('Empty search result shows HBEmptyState', (tester) async {
    await tester.pumpWidget(wrap(const MedicalRecordsScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'nonexistent-record-xyz');
    await tester.pumpAndSettle();

    expect(find.text('No records found'), findsOneWidget);
  });
}
