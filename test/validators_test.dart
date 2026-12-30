import 'package:flutter_test/flutter_test.dart';

import 'package:bilzet_mobile_app/core/validators/input_validators.dart';

void main() {
  group('InputValidators', () {
    test('required rejects blank values', () {
      expect(InputValidators.required('  '), isNotNull);
      expect(InputValidators.required('BILZET'), isNull);
    });

    test('email accepts valid addresses and rejects invalid ones', () {
      expect(InputValidators.email('rathika@example.com'), isNull);
      expect(InputValidators.email('not-an-email'), isNotNull);
      expect(InputValidators.email('', optional: true), isNull);
    });

    test('mobile accepts 10-digit Indian numbers with or without +91', () {
      expect(InputValidators.mobile('9876543210'), isNull);
      expect(InputValidators.mobile('+91 98765 43210'), isNull);
      expect(InputValidators.mobile('12345'), isNotNull);
    });

    test('password must be at least 8 characters', () {
      expect(InputValidators.password('short'), isNotNull);
      expect(InputValidators.password('password123'), isNull);
    });

    test('GSTIN is optional and must be 15 alphanumeric characters', () {
      expect(InputValidators.gstin(''), isNull);
      expect(InputValidators.gstin('29ABCDE1234F1Z5'), isNull);
      expect(InputValidators.gstin('29ABCDE1234F1Z'), isNotNull);
      expect(InputValidators.gstin('29ABCDE1234F1Z5!'), isNotNull);
    });

    test('pincode must be 6 digits', () {
      expect(InputValidators.pincode('560001'), isNull);
      expect(InputValidators.pincode('5600'), isNotNull);
    });
  });
}
