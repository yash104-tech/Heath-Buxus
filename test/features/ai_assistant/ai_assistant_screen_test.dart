import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_buxus/features/ai_assistant/presentation/screens/ai_assistant_screen.dart';

void main() {
  testWidgets('AI Assistant shows welcome message with AI-generated label', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AiAssistantScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Health Buxus AI Assistant'), findsOneWidget);
    expect(find.text('AI-GENERATED'), findsWidgets);
    expect(find.text('Explain my last lab report'), findsOneWidget);
  });

  testWidgets('sending a message shows it and triggers an assistant reply', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AiAssistantScreen())),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'What does elevated blood pressure mean?',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(
      find.text('What does elevated blood pressure mean?'),
      findsOneWidget,
    );
    expect(find.textContaining('systolic'), findsOneWidget);
  });
}
