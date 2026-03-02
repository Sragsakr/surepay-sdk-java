import 'package:flutter_test/flutter_test.dart';

import 'package:surepay_sdk/surepay_sdk.dart';

void main() {
  test('SurePayError.fromCode returns SurePayPosError for code -2', () {
    final posErr = SurePayError.fromCode(-2);
    expect(posErr, isA<SurePayPosError>());
    expect(posErr.code, -2);
    expect(posErr.message, 'Cancel key pressed');
  });

  test('SurePayError.fromCode returns SurePayIntegrationError for code -1001', () {
    final intErr = SurePayError.fromCode(-1001);
    expect(intErr, isA<SurePayIntegrationError>());
    expect(intErr.code, -1001);
    expect(intErr.message, 'Failed to send data');
  });

  test('SurePayError.fromCode returns base SurePayError for unknown code', () {
    final unknown = SurePayError.fromCode(999);
    expect(unknown, isA<SurePayError>());
    expect(unknown.code, 999);
  });

  test('SurePayClient can be instantiated with host and port', () {
    final client = SurePayClient(
      host: '127.0.0.1',
      port: 12345,
    );
    expect(client, isNotNull);
  });
}
