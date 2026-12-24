import 'package:delibox/core/utils/validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppValidator.normalizePhoneNumber', () {
    test('keeps local Egyptian mobiles', () {
      expect(AppValidator.normalizePhoneNumber('01012345678'), '01012345678');
      expect(AppValidator.normalizePhoneNumber('01112345678'), '01112345678');
      expect(AppValidator.normalizePhoneNumber('01212345678'), '01212345678');
      expect(AppValidator.normalizePhoneNumber('01512345678'), '01512345678');
    });

    test('converts 2010 international Vodafone numbers to 010', () {
      expect(AppValidator.normalizePhoneNumber('201012345678'), '01012345678');
      expect(AppValidator.normalizePhoneNumber('+201012345678'), '01012345678');
      expect(AppValidator.normalizePhoneNumber('00201012345678'), '01012345678');
      expect(AppValidator.normalizePhoneNumber('+20 10 1234 5678'), '01012345678');
    });

    test('converts the other international prefixes', () {
      expect(AppValidator.normalizePhoneNumber('201112345678'), '01112345678');
      expect(AppValidator.normalizePhoneNumber('201212345678'), '01212345678');
      expect(AppValidator.normalizePhoneNumber('201512345678'), '01512345678');
    });
  });

  group('AppValidator.validatePhoneNumber', () {
    test('accepts local and 2010 international numbers', () {
      expect(AppValidator.validatePhoneNumber('01012345678'), isNull);
      expect(AppValidator.validatePhoneNumber('201012345678'), isNull);
      expect(AppValidator.validatePhoneNumber('+201112345678'), isNull);
    });

    test('rejects incomplete or unknown prefixes', () {
      expect(AppValidator.validatePhoneNumber('20101234567'), isNotNull);
      expect(AppValidator.validatePhoneNumber('01312345678'), isNotNull);
      expect(AppValidator.validatePhoneNumber(''), isNotNull);
    });
  });

  group('EgyptianPhoneInputFormatter', () {
    test('rewrites a pasted 2010 number to 010', () {
      expect(
        EgyptianPhoneInputFormatter.format('+20 10 1234 5678'),
        '01012345678',
      );
    });

    test('lets the user keep typing a 2010 prefix until it is complete', () {
      expect(EgyptianPhoneInputFormatter.format('2010'), '2010');
      expect(EgyptianPhoneInputFormatter.format('201012345678'), '01012345678');
    });
  });
}
