import 'package:flutter_test/flutter_test.dart';
import 'package:surepay_sdk/src/protocol/response_parser.dart';
import 'package:surepay_sdk/surepay_sdk.dart';

void main() {
  group('ResponseParser.parseReconciliationResponse', () {
    test('returns ReconciliationSuccess for valid payload with status 0', () {
      final result = ResponseParser.parseReconciliationResponse('0code|text');
      expect(result, isA<ReconciliationSuccess>());
      if (result is ReconciliationSuccess) {
        expect(result.status, 0);
        expect(result.matchedCode, 'code');
        expect(result.matchedText, 'text');
      }
    });

    test('returns ReconciliationSuccess for non-zero status', () {
      final result = ResponseParser.parseReconciliationResponse('1code|text');
      expect(result, isA<ReconciliationSuccess>());
      if (result is ReconciliationSuccess) {
        expect(result.status, 1);
      }
    });

    test('returns ReconciliationFailure for empty payload', () {
      final result = ResponseParser.parseReconciliationResponse('');
      expect(result, isA<ReconciliationFailure>());
    });

    test('returns ReconciliationFailure for invalid status character', () {
      final result = ResponseParser.parseReconciliationResponse('xcode|text');
      expect(result, isA<ReconciliationFailure>());
    });

    test('returns ReconciliationFailure when pipe-separated fields count is not 2', () {
      final result = ResponseParser.parseReconciliationResponse('0one');
      expect(result, isA<ReconciliationFailure>());
    });
  });
}
