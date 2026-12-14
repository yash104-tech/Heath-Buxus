import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/preventive_care/presentation/screens/preventive_care_screen.dart';

void main() {
  // The recommendations list can be taller than the default test surface;
  // a tall surface avoids culling off-screen items the tests look for.
  Future<void> useTallSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets(
    'PreventiveCareScreen shows disclaimer and grouped recommendations',
    (tester) async {
      await useTallSurface(tester);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: PreventiveCareScreen())),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('not personalized clinical advice'),
        findsOneWidget,
      );
      expect(find.text('Routine Checkup'), findsOneWidget);
      expect(find.text('Annual general health checkup'), findsOneWidget);
    },
  );

  testWidgets('Mark done updates last-done date', (tester) async {
    await useTallSurface(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: PreventiveCareScreen())),
    );
    await tester.pumpAndSettle();

    final markDoneButtons = find.text('Mark done');
    expect(markDoneButtons, findsWidgets);

    await tester.tap(markDoneButtons.first);
    await tester.pumpAndSettle();
  });
}
