import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_buxus/features/health_education/presentation/screens/blog_feed_screen.dart';

void main() {
  testWidgets('BlogFeedScreen shows latest posts and a sponsored badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: BlogFeedScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Latest'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.textContaining('Sponsored'), findsWidgets);
  });
}
