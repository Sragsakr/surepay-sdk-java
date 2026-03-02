import 'package:flutter_test/flutter_test.dart';
import 'package:surepay_sdk/surepay_sdk.dart';

void main() {
  group('SurePayError.fromCode', () {
    test('returns SurePayPosError for known POS code -2', () {
      final err = SurePayError.fromCode(-2);
      expect(err, isA<SurePayPosError>());
      expect(err.code, -2);
      expect(err.message, 'Cancel key pressed');
    });

    test('returns SurePayPosError for known POS code -59', () {
      final err = SurePayError.fromCode(-59);
      expect(err, isA<SurePayPosError>());
      expect(err.code, -59);
      expect(err.message, 'No connection');
    });

    test('returns SurePayIntegrationError for known integration code -1001', () {
      final err = SurePayError.fromCode(-1001);
      expect(err, isA<SurePayIntegrationError>());
      expect(err.code, -1001);
      expect(err.message, 'Failed to send data');
    });

    test('returns SurePayIntegrationError for known integration code -1007', () {
      final err = SurePayError.fromCode(-1007);
      expect(err, isA<SurePayIntegrationError>());
      expect(err.code, -1007);
      expect(err.message, 'Invalid amount');
    });

    test('returns base SurePayError for unknown code outside ranges', () {
      final err = SurePayError.fromCode(999);
      expect(err, isA<SurePayError>());
      expect(err.code, 999);
      expect(err.message, contains('999'));
    });

    test('returns SurePayPosError with message for unknown code in POS range -1 to -59', () {
      final err = SurePayError.fromCode(-10);
      expect(err, isA<SurePayPosError>());
      expect(err.code, -10);
      expect(err.message, contains('Unknown POS'));
    });

    test('returns SurePayIntegrationError with message for unknown code in integration range', () {
      final err = SurePayError.fromCode(-1005);
      expect(err, isA<SurePayIntegrationError>());
      expect(err.code, -1005);
      expect(err.message, 'Invalid timeout');
    });
  });

  group('Edge cases: unknown and boundary error codes', () {
    test('fromCode returns base SurePayError for positive unknown code', () {
      final err = SurePayError.fromCode(1);
      expect(err, isA<SurePayError>());
      expect(err.code, 1);
    });

    test('fromCode returns SurePayPosError for boundary -1', () {
      final err = SurePayError.fromCode(-1);
      expect(err, isA<SurePayPosError>());
      expect(err.message, 'Wrong function parameters');
    });

    test('fromCode returns SurePayIntegrationError for boundary -1000', () {
      final err = SurePayError.fromCode(-1000);
      expect(err, isA<SurePayIntegrationError>());
      expect(err.message, 'COM port not opened');
    });
  });
}
