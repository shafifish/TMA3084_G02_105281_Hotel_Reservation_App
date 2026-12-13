import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai/ai_service.dart';
import 'package:hotel_reservation_app/ai/fake_ai_service.dart';
import 'package:hotel_reservation_app/screens/ai_screen.dart';

Future<void> pumpAi(WidgetTester tester, AiService service) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: AiScreen(service: service)));
}

void main() {
  testWidgets('empty state asks the user to begin', (WidgetTester t) async {
    await pumpAi(t, FakeAiService.answers('anything'));
    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('a blank question does not call the service',
      (WidgetTester t) async {
    final FakeAiService service = FakeAiService.answers('unused');
    await pumpAi(t, service);
    await t.tap(find.text('Ask'));
    await t.pump();
    expect(service.lastPrompt, isNull);
    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('success shows the answer', (WidgetTester t) async {
    await pumpAi(t, FakeAiService.answers('Summer Lodge at RM 120.'));
    await t.enterText(find.byType(TextField), 'Which hotel is cheapest?');
    await t.tap(find.text('Ask'));
    await t.pumpAndSettle();
    expect(find.text('Summer Lodge at RM 120.'), findsOneWidget);
  });

  testWidgets('loading locks the button and shows a spinner',
      (WidgetTester t) async {
    await pumpAi(t, FakeAiService.slow());
    await t.enterText(find.byType(TextField), 'Tell me about the rooms');
    await t.tap(find.text('Ask'));
    await t.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Thinking...'), findsOneWidget);
    final FilledButton button =
        t.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull, reason: 'the button must be locked');

    await t.pumpAndSettle();
  });

  testWidgets('an error shows the message and a retry button',
      (WidgetTester t) async {
    await pumpAi(t, FakeAiService.fails(AiException('Timed out.')));
    await t.enterText(find.byType(TextField), 'Anything');
    await t.tap(find.text('Ask'));
    await t.pumpAndSettle();
    expect(find.text('Timed out.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a rate limit shows the wait message', (WidgetTester t) async {
    await pumpAi(t, FakeAiService.fails(RateLimitException()));
    await t.enterText(find.byType(TextField), 'Anything');
    await t.tap(find.text('Ask'));
    await t.pumpAndSettle();
    expect(find.textContaining('Too many requests'), findsOneWidget);
  });

  testWidgets('an empty answer is treated as a failure',
      (WidgetTester t) async {
    await pumpAi(t, FakeAiService.answers('   '));
    await t.enterText(find.byType(TextField), 'Anything');
    await t.tap(find.text('Ask'));
    await t.pumpAndSettle();
    expect(find.text('No answer.'), findsOneWidget);
  });
}
