import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth/auth_validators.dart';

void main() {
  group('validateEmail', () {
    test('rejects null', () => expect(validateEmail(null),
        'Please enter your email'));
    test('rejects blank', () => expect(validateEmail('   '),
        'Please enter your email'));
    test('rejects a missing domain', () => expect(
        validateEmail('shaf@hotel'), 'Enter a valid email address'));
    test('rejects a missing at sign', () => expect(
        validateEmail('shaf.hotel.com'), 'Enter a valid email address'));
    test('accepts a normal address',
        () => expect(validateEmail('shaf@hotel.com'), isNull));
  });

  group('validatePassword', () {
    test('rejects null',
        () => expect(validatePassword(null), 'Please enter a password'));
    test('rejects empty',
        () => expect(validatePassword(''), 'Please enter a password'));
    test('rejects five characters', () => expect(validatePassword('12345'),
        'Password must be at least 6 characters'));
    test('accepts six characters',
        () => expect(validatePassword('123456'), isNull));
  });

  group('validateConfirmPassword', () {
    test('rejects empty', () => expect(
        validateConfirmPassword('', 'secret1'),
        'Please confirm your password'));
    test('rejects a mismatch', () => expect(
        validateConfirmPassword('secret2', 'secret1'),
        'Passwords do not match'));
    test('accepts a match',
        () => expect(validateConfirmPassword('secret1', 'secret1'), isNull));
  });

  group('describeAuthError', () {
    test('explains an email already in use', () => expect(
        describeAuthError('email-already-in-use'), contains('already')));
    test('explains a weak password',
        () => expect(describeAuthError('weak-password'), contains('longer')));
    test('explains wrong credentials', () => expect(
        describeAuthError('wrong-password'), 'Email or password is wrong.'));
    test('explains no network', () => expect(
        describeAuthError('network-request-failed'), contains('connection')));
    test('falls back for an unknown code', () => expect(
        describeAuthError('something-new'), 'Sign in failed. Please try again.'));
  });
}
