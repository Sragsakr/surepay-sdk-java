import 'package:flutter_test/flutter_test.dart';
import 'package:surepay_sdk/src/protocol/response_parser.dart';
import 'package:surepay_sdk/surepay_sdk.dart';

import '../helpers/fake_transport.dart';

void main() {
  group('parseTransactionResponse', () {
    test('returns TransactionSuccess for valid success payload', () {
      const payload = '0 pan|scheme|dt|auth|rc|ref|mid|amt|tid';
      final result = ResponseParser.parseTransactionResponse(payload);
      expect(result, isA<TransactionSuccess>());
      if (result is TransactionSuccess) {
        expect(result.response.status, 0);
        expect(result.response.referenceNo, 'ref');
        expect(result.response.amount, 'amt');
      }
    });

    test('returns TransactionFailure for empty payload', () {
      final result = ResponseParser.parseTransactionResponse('');
      expect(result, isA<TransactionFailure>());
    });
  });

  group('SurePayClient.performPurchase', () {
    test('returns TransactionFailure for invalid amount without calling transport', () async {
      final fake = FakeTransport();
      final client = SurePayClient(
        host: '127.0.0.1',
        port: 7070,
        transportForTesting: fake,
      );
      final result = await client.performPurchase('invalid');
      expect(result, isA<TransactionFailure>());
      if (result is TransactionFailure) {
        expect(result.error.code, -1007);
      }
      expect(fake.sentFrames, isEmpty);
    });

    test('returns TransactionSuccess when fake returns valid transaction payload', () async {
      final fake = FakeTransport();
      final client = SurePayClient(
        host: '127.0.0.1',
        port: 7070,
        transportForTesting: fake,
      );
      await client.connect();
      fake.setNextResponse('00050 pan|scheme|dt|auth|rc|ref|mid|amt|tid');
      final result = await client.performPurchase('000000000100');
      expect(result, isA<TransactionSuccess>());
      await client.disconnect();
    });
  });
}
