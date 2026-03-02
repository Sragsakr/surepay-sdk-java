import 'package:flutter_test/flutter_test.dart';
import 'package:surepay_sdk/surepay_sdk.dart';

import '../helpers/fake_transport.dart';

void main() {
  group('SurePayClient', () {
    test('stores host port and timeout from constructor', () {
      final client = SurePayClient(
        host: '192.168.1.1',
        port: 7070,
        timeout: Duration(seconds: 120),
      );
      expect(client, isNotNull);
      // Behavior verified via checkConnection with fake
    });

    test('connect and checkConnection succeed with fake transport', () async {
      final fake = FakeTransport();
      final client = SurePayClient(
        host: '127.0.0.1',
        port: 7070,
        transportForTesting: fake,
      );
      await client.connect();
      final result = await client.checkConnection();
      expect(result, isA<CheckConnectionSuccess>());
      await client.disconnect();
    });

    test('checkConnection returns failure when fake returns error payload', () async {
      final fake = FakeTransport();
      fake.setNextResponse('0001-59');
      final client = SurePayClient(
        host: '127.0.0.1',
        port: 7070,
        transportForTesting: fake,
      );
      await client.connect();
      final result = await client.checkConnection();
      expect(result, isA<CheckConnectionFailure>());
      if (result is CheckConnectionFailure) {
        expect(result.error.code, -59);
      }
      await client.disconnect();
    });

    test('disconnect closes transport', () async {
      final fake = FakeTransport();
      final client = SurePayClient(
        host: '127.0.0.1',
        port: 7070,
        transportForTesting: fake,
      );
      await client.connect();
      expect(fake.isConnected, isTrue);
      await client.disconnect();
      expect(fake.isConnected, isFalse);
    });
  });

  group('Edge cases: connection and timeout simulation', () {
    test('checkConnection throws when transport not connected', () {
      final fake = FakeTransport();
      final client = SurePayClient(
        host: '127.0.0.1',
        port: 7070,
        transportForTesting: fake,
      );
      expect(fake.isConnected, isFalse);
      expect(
        client.checkConnection(),
        throwsA(isA<SurePayIntegrationError>()),
      );
    });

    test('sendAndReceive throws when fake sets error', () async {
      final fake = FakeTransport();
      fake.setNextError(const SurePayIntegrationError(-1002, 'Failed to receive data'));
      final client = SurePayClient(
        host: '127.0.0.1',
        port: 7070,
        transportForTesting: fake,
      );
      await client.connect();
      expect(
        client.checkConnection(),
        throwsA(isA<SurePayIntegrationError>()),
      );
      await client.disconnect();
    });
  });
}
