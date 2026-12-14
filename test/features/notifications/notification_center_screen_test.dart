import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_buxus/features/notifications/presentation/screens/notification_center_screen.dart';

void main() {
  testWidgets(
    'NotificationCenterScreen groups unread and earlier notifications',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: NotificationCenterScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Unread'), findsOneWidget);
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('Time for Metformin 500mg'), findsOneWidget);
    },
  );

  testWidgets('Marking all as read clears the unread section', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NotificationCenterScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Unread'), findsNothing);
  });
}
