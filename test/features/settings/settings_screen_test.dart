import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/settings/presentation/screens/settings_screen.dart';

void main() {
  // Settings has many sections and is taller than the default test
  // surface; a tall surface avoids culling off-screen items.
  Future<void> useTallSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets('SettingsScreen renders all sections', (tester) async {
    await useTallSurface(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SettingsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Privacy & security'), findsOneWidget);
    expect(find.text('Notifications & preferences'), findsOneWidget);
    expect(find.text('Data'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('Delete account navigates to a clearly-labeled demo flow', (
    tester,
  ) async {
    await useTallSurface(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SettingsScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();

    expect(find.text('Request account deletion'), findsOneWidget);
  });
}
