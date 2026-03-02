import 'package:flutter_test/flutter_test.dart';
import 'package:surepay_sdk/src/validation/request_validator.dart';

void main() {
  group('RequestValidator.validateAmount', () {
    test('returns null for valid 12-digit amount', () {
      expect(RequestValidator.validateAmount('000000000100'), isNull);
      expect(RequestValidator.validateAmount('999999999999'), isNull);
    });

    test('returns error code for invalid length', () {
      expect(RequestValidator.validateAmount('123'), -1007);
      expect(RequestValidator.validateAmount('12345678901234'), -1007);
    });

    test('returns error code for non-digit characters', () {
      expect(RequestValidator.validateAmount('00000000010a'), -1007);
    });
  });

  group('RequestValidator.validateClientReference', () {
    test('returns null for valid reference', () {
      expect(RequestValidator.validateClientReference('ref1'), isNull);
      expect(RequestValidator.validateClientReference('a' * 20), isNull);
    });

    test('returns error code for empty', () {
      expect(RequestValidator.validateClientReference(''), -1008);
    });

    test('returns error code for over 20 chars', () {
      expect(RequestValidator.validateClientReference('a' * 21), -1008);
    });
  });

  group('RequestValidator.validateReferenceNo', () {
    test('returns null for valid 12-digit reference', () {
      expect(RequestValidator.validateReferenceNo('000000000001'), isNull);
    });

    test('returns error code for wrong length or non-digits', () {
      expect(RequestValidator.validateReferenceNo('123'), -1009);
      expect(RequestValidator.validateReferenceNo('12345678901a'), -1009);
    });
  });

  group('RequestValidator.validateDate', () {
    test('returns null for valid DDMMYYYY', () {
      expect(RequestValidator.validateDate('01012024'), isNull);
      expect(RequestValidator.validateDate('31122024'), isNull);
    });

    test('returns error code for invalid length or format', () {
      expect(RequestValidator.validateDate('010124'), -1010);
      expect(RequestValidator.validateDate('32012024'), -1010);
      expect(RequestValidator.validateDate('01002024'), -1010);
    });
  });

  group('RequestValidator.validateAuthCode', () {
    test('returns null for 6-char auth code', () {
      expect(RequestValidator.validateAuthCode('123456'), isNull);
    });

    test('returns error code for wrong length', () {
      expect(RequestValidator.validateAuthCode('12345'), -1011);
      expect(RequestValidator.validateAuthCode('1234567'), -1011);
    });
  });

  group('RequestValidator.validatePassword', () {
    test('returns null for 5-char password', () {
      expect(RequestValidator.validatePassword('12345'), isNull);
    });

    test('returns error code for wrong length', () {
      expect(RequestValidator.validatePassword('1234'), -1005);
      expect(RequestValidator.validatePassword('123456'), -1005);
    });
  });
}
