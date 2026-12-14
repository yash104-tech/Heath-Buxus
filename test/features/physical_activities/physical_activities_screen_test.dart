import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_buxus/features/physical_activities/presentation/screens/physical_activities_screen.dart';

void main() {
  testWidgets('Physical Activities screen shows seeded demo habits and logs', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: PhysicalActivitiesScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Physical Activities'), findsOneWidget);
    expect(find.text('Yoga'), findsWidgets);
    expect(find.text('Running'), findsOneWidget);
  });
}
