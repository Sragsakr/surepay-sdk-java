import 'package:flutter_test/flutter_test.dart';

import 'package:surepay_sdk/surepay_sdk.dart';

void main() {
  test('SurePayError.fromCode returns correct error types', () {
    final posErr = SurePayError.fromCode(-2);
    expect(posErr, isA<SurePayPosError>());
    expect(posErr.code, -2);
    expect(posErr.message, 'Cancel key pressed');

    final intErr = SurePayError.fromCode(-1001);
    expect(intErr, isA<SurePayIntegrationError>());
    expect(intErr.code, -1001);
    expect(intErr.message, 'Failed to send data');

    final unknown = SurePayError.fromCode(999);
    expect(unknown, isA<SurePayError>());
    expect(unknown.code, 999);
  });

  test('SurePayClient can be instantiated', () {
    final client = SurePayClient(
      host: '127.0.0.1',
      port: 12345,
    );
    expect(client, isNotNull);
  });
}
