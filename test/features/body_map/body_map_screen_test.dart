import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/body_map/presentation/screens/body_map_screen.dart';

void main() {
  testWidgets('BodyMapScreen shows mode toggle and disclaimer', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: BodyMapScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Medical History'), findsOneWidget);
    expect(find.text('Recommended Tests'), findsOneWidget);
    expect(find.textContaining('not a diagnosis'), findsOneWidget);
  });

  testWidgets('BodyMapScreen switches to recommended tests mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: BodyMapScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recommended Tests'));
    await tester.pumpAndSettle();

    expect(find.byType(GestureDetector), findsWidgets);
  });
}
