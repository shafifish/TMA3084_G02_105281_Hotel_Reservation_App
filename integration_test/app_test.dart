import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai/fake_ai_service.dart';
import 'package:hotel_reservation_app/app_theme.dart';
import 'package:hotel_reservation_app/auth/auth_service.dart';
import 'package:hotel_reservation_app/data/hotel_repository.dart';
import 'package:hotel_reservation_app/screens/home_screen.dart';
import 'package:integration_test/integration_test.dart';

/// Runs the real app on a device, with fakes in place of Firebase so the
/// test needs no credentials.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Widget app() => MaterialApp(
        theme: buildHotelTheme(),
        home: HomeScreen(
          auth: FakeAuthService(),
          repository: FakeHotelRepository(seedHotels),
          ai: FakeAiService.answers('Summer Lodge at RM 120 per night.'),
        ),
      );

  testWidgets('a guest signs up, then books a room',
      (WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Welcome, guest'), findsOneWidget);

    await tester.tap(find.text('New User Account'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'guest@hotel.com');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'secret1');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'), 'secret1');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Account created'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book a Room'));
    await tester.pumpAndSettle();

    expect(find.text('Your details'), findsOneWidget);
    expect(find.text('Reserve'), findsOneWidget);
  });

  testWidgets('a guest asks the AI a question', (WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ask AI'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byType(TextField), 'Which hotel is cheapest?');
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Summer Lodge'), findsOneWidget);
  });
}
