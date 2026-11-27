import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null', () {
      expect(validateName(null), 'Please enter your name');
    });
    test('rejects an empty string', () {
      expect(validateName('   '), 'Please enter your name');
    });
    test('rejects a name shorter than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });
    test('accepts a normal name', () {
      expect(validateName('Ali Hassan'), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects an empty string', () {
      expect(validateEmail(''), 'Please enter your email');
    });
    test('rejects an address with no domain', () {
      expect(validateEmail('ali@hotel'), 'Enter a valid email address');
    });
    test('accepts a normal address', () {
      expect(validateEmail('ali@hotel.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects an empty string', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });
    test('rejects letters', () {
      expect(validatePhone('01234abcde'), 'Use 10 or 11 digits, numbers only');
    });
    test('rejects fewer than 10 digits', () {
      expect(validatePhone('012345678'), 'Use 10 or 11 digits, numbers only');
    });
    test('accepts 10 digits', () {
      expect(validatePhone('0123456789'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects no date', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });
    test('accepts a date', () {
      expect(validateCheckIn(DateTime(2026, 12, 1)), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects an unticked policy box', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });
    test('accepts a ticked policy box', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
