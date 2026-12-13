import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth/auth_service.dart';
import 'package:hotel_reservation_app/screens/login_screen.dart';
import 'package:hotel_reservation_app/screens/signup_screen.dart';

Future<void> pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: screen));
}

void main() {
  group('SignUpScreen', () {
    testWidgets('an empty form reports all three fields',
        (WidgetTester t) async {
      await pump(t, SignUpScreen(auth: FakeAuthService()));
      await t.tap(find.text('Create account'));
      await t.pump();
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter a password'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
    });

    testWidgets('mismatched passwords are caught', (WidgetTester t) async {
      final FakeAuthService auth = FakeAuthService();
      await pump(t, SignUpScreen(auth: auth));
      await t.enterText(find.widgetWithText(TextFormField, 'Email'),
          'shaf@hotel.com');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'secret1');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Confirm password'), 'secret2');
      await t.tap(find.text('Create account'));
      await t.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(auth.created, isEmpty);
    });

    testWidgets('a valid form creates the account', (WidgetTester t) async {
      final FakeAuthService auth = FakeAuthService();
      await pump(t, SignUpScreen(auth: auth));
      await t.enterText(find.widgetWithText(TextFormField, 'Email'),
          'shaf@hotel.com');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'secret1');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Confirm password'), 'secret1');
      await t.tap(find.text('Create account'));
      await t.pumpAndSettle();
      expect(auth.created, <String>['shaf@hotel.com']);
      expect(find.textContaining('Account created'), findsOneWidget);
    });

    testWidgets('a rejected email is explained in plain words',
        (WidgetTester t) async {
      await pump(
          t, SignUpScreen(auth: FakeAuthService(failWith: 'email-already-in-use')));
      await t.enterText(find.widgetWithText(TextFormField, 'Email'),
          'taken@hotel.com');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'secret1');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Confirm password'), 'secret1');
      await t.tap(find.text('Create account'));
      await t.pumpAndSettle();
      expect(find.textContaining('already'), findsOneWidget);
    });
  });

  group('LoginScreen', () {
    testWidgets('an empty form reports both fields', (WidgetTester t) async {
      await pump(t, LoginScreen(auth: FakeAuthService()));
            await t.tap(find.widgetWithText(FilledButton, 'Login'));
      await t.pump();
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter a password'), findsOneWidget);
    });

    testWidgets('a good login signs the user in', (WidgetTester t) async {
      final FakeAuthService auth = FakeAuthService();
      await pump(t, LoginScreen(auth: auth));
      await t.enterText(find.widgetWithText(TextFormField, 'Email'),
          'shaf@hotel.com');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'secret1');
      await t.tap(find.widgetWithText(FilledButton, 'Login'));
      await t.pumpAndSettle();
      expect(auth.currentEmail, 'shaf@hotel.com');
    });

    testWidgets('a wrong password is explained', (WidgetTester t) async {
      await pump(t,
          LoginScreen(auth: FakeAuthService(failWith: 'wrong-password')));
      await t.enterText(find.widgetWithText(TextFormField, 'Email'),
          'shaf@hotel.com');
      await t.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'wrongpass');
      await t.tap(find.widgetWithText(FilledButton, 'Login'));
      await t.pumpAndSettle();
      expect(find.text('Email or password is wrong.'), findsOneWidget);
    });
  });
}
