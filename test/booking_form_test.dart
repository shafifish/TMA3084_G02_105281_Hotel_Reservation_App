import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

void main() {
  final Finder nameField = find.widgetWithText(TextFormField, 'Guest name');
  final Finder phoneField = find.widgetWithText(TextFormField, 'Phone number');
  final Finder dateButton = find.text('Choose check-in date');
  final Finder policyTile = find.byType(CheckboxListTile);
  final Finder reserveButton = find.text('Reserve');

  // The wording comes from the specification, not from the app's own
  // validators, so a change to a message breaks the test on purpose.
  const String emptyNameError = 'Please enter your name';
  const String emptyPhoneError = 'Please enter your phone number';
  const String emptyDateError = 'Choose a check-in date';
  const String emptyPolicyError = 'Please accept the hotel policy';
  const String shortNameError = 'Name must have at least 3 characters';
  const String shortPhoneError = 'Use 10 or 11 digits, numbers only';

  // A tall test screen so the whole form fits and no tap lands off-screen.
  Future<void> openForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
  }

  void expectBelow(WidgetTester tester, Finder lower, Finder upper) {
    expect(
      tester.getTopLeft(lower).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(upper).dy),
    );
  }

  testWidgets(
      'AC1 empty form: tapping Reserve shows errors under name, phone, '
      'check-in date and hotel policy', (WidgetTester tester) async {
    await openForm(tester);

    await tester.tap(reserveButton);
    await tester.pump();

    expect(
      find.descendant(of: nameField, matching: find.text(emptyNameError)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: phoneField, matching: find.text(emptyPhoneError)),
      findsOneWidget,
    );

    final Finder dateError = find.text(emptyDateError);
    expect(dateError, findsOneWidget);
    expectBelow(tester, dateError, dateButton);

    final Finder policyError = find.text(emptyPolicyError);
    expect(policyError, findsOneWidget);
    expectBelow(tester, policyError, policyTile);
  });

  testWidgets(
      'AC2 name shorter than 3 characters: tapping Reserve shows '
      '"$shortNameError"', (WidgetTester tester) async {
    await openForm(tester);

    await tester.enterText(nameField, 'Al');
    await tester.tap(reserveButton);
    await tester.pump();

    expect(
      find.descendant(of: nameField, matching: find.text(shortNameError)),
      findsOneWidget,
    );
  });

  testWidgets(
      'AC3 phone with fewer than 10 digits: tapping Reserve shows '
      '"$shortPhoneError"', (WidgetTester tester) async {
    await openForm(tester);

    await tester.enterText(phoneField, '01234');
    await tester.tap(reserveButton);
    await tester.pump();

    expect(
      find.descendant(of: phoneField, matching: find.text(shortPhoneError)),
      findsOneWidget,
    );
  });

  testWidgets(
      'AC4 valid name, phone, date and accepted policy: tapping Reserve '
      'opens the Choose Your Room screen', (WidgetTester tester) async {
    await openForm(tester);

    await tester.enterText(nameField, 'Aisyah Rahman');
    await tester.enterText(phoneField, '0123456789');

    await tester.tap(dateButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dateButton, findsNothing, reason: 'a date should now be chosen');

    await tester.tap(policyTile);
    await tester.pump();

    await tester.tap(reserveButton);
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets(
      'AC5 name error showing: typing a valid name makes the error disappear',
      (WidgetTester tester) async {
    await openForm(tester);

    // Given: the error is put on screen by the Reserve tap, not by typing,
    // so this test still fails if the Reserve button stops validating.
    await tester.tap(reserveButton);
    await tester.pump();
    expect(find.text(emptyNameError), findsOneWidget);

    // When: the guest types a valid name.
    await tester.enterText(nameField, 'Aisyah Rahman');
    await tester.pump();

    // Then: the error is gone.
    expect(find.text(emptyNameError), findsNothing);
    expect(tester.state<FormFieldState<String>>(nameField).hasError, isFalse);
  });
}
