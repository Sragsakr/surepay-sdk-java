import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:surepay_sdk/src/protocol/frame.dart';
import 'package:surepay_sdk/src/protocol/response_parser.dart';
import 'package:surepay_sdk/surepay_sdk.dart';

void main() {
  group('FrameBuilder.build', () {
    test('produces STX body ETX for function id and payload', () {
      final bytes = FrameBuilder.build('0005', '000000000100');
      expect(bytes.first, 0x02);
      expect(bytes.last, 0x03);
      final body = utf8.decode(bytes.sublist(1, bytes.length - 1));
      expect(body, '0005000000000100');
    });

    test('produces valid frame for empty payload', () {
      final bytes = FrameBuilder.build('0001');
      expect(bytes.first, 0x02);
      expect(bytes.last, 0x03);
      expect(utf8.decode(bytes.sublist(1, bytes.length - 1)), '0001');
    });
  });

  group('FrameParser.extractPayload', () {
    test('extracts payload from valid frame', () {
      final frame = [0x02, ...utf8.encode('00010'), 0x03];
      final payload = FrameParser.extractPayload(frame);
      expect(payload, '00010');
    });

    test('throws FormatException when missing STX', () {
      final frame = [0x03, ...utf8.encode('00010')];
      expect(() => FrameParser.extractPayload(frame), throwsFormatException);
    });

    test('throws FormatException when missing ETX', () {
      final frame = [0x02, ...utf8.encode('00010')];
      expect(() => FrameParser.extractPayload(frame), throwsFormatException);
    });

    test('throws ArgumentError for empty bytes', () {
      expect(() => FrameParser.extractPayload([]), throwsArgumentError);
    });
  });

  group('ResponseParser.parseTransactionResponse', () {
    test('returns TransactionSuccess for valid payload with 9 fields', () {
      const payload = '0 pan|scheme|dt|auth|rc|ref|mid|amt|tid';
      final result = ResponseParser.parseTransactionResponse(payload);
      expect(result, isA<TransactionSuccess>());
      if (result is TransactionSuccess) {
        expect(result.response.status, 0);
        expect(result.response.referenceNo, 'ref');
      }
    });

    test('returns TransactionFailure for empty payload', () {
      final result = ResponseParser.parseTransactionResponse('');
      expect(result, isA<TransactionFailure>());
    });

    test('returns TransactionFailure for invalid status character', () {
      final result = ResponseParser.parseTransactionResponse('x rest');
      expect(result, isA<TransactionFailure>());
    });

    test('returns TransactionFailure when field count is not 9', () {
      final result = ResponseParser.parseTransactionResponse('0 a|b|c');
      expect(result, isA<TransactionFailure>());
    });
  });

  group('ResponseParser.parseReconciliationResponse', () {
    test('returns ReconciliationSuccess for valid payload', () {
      final result = ResponseParser.parseReconciliationResponse('0code|text');
      expect(result, isA<ReconciliationSuccess>());
      if (result is ReconciliationSuccess) {
        expect(result.status, 0);
        expect(result.matchedCode, 'code');
        expect(result.matchedText, 'text');
      }
    });

    test('returns ReconciliationFailure for empty payload', () {
      final result = ResponseParser.parseReconciliationResponse('');
      expect(result, isA<ReconciliationFailure>());
    });

    test('returns ReconciliationFailure when field count is not 2', () {
      final result = ResponseParser.parseReconciliationResponse('0onlyOne');
      expect(result, isA<ReconciliationFailure>());
    });
  });

  group('ResponseParser.parseTerminalInfoResponse', () {
    test('returns TerminalInfo for valid payload', () {
      final result = ResponseParser.parseTerminalInfoResponse('0 model|tid|serial|42');
      expect(result.modelName, 'model');
      expect(result.terminalId, 'tid');
      expect(result.serialNumber, 'serial');
      expect(result.simMnc, 42);
    });

    test('throws for empty payload', () {
      expect(
        () => ResponseParser.parseTerminalInfoResponse(''),
        throwsA(isA<SurePayIntegrationError>()),
      );
    });

    test('throws when field count is not 4', () {
      expect(
        () => ResponseParser.parseTerminalInfoResponse('0 a|b'),
        throwsA(isA<SurePayIntegrationError>()),
      );
    });
  });

  group('Edge cases: malformed and truncated payloads', () {
    test('parseTransactionResponse returns failure for payload with missing space after status', () {
      final result = ResponseParser.parseTransactionResponse('0');
      expect(result, isA<TransactionFailure>());
    });

    test('parseTransactionResponse returns failure for payload with too few pipe fields', () {
      final result = ResponseParser.parseTransactionResponse('0 a|b|c');
      expect(result, isA<TransactionFailure>());
    });

    test('FrameParser.extractPayload throws for frame with only STX (missing ETX)', () {
      expect(() => FrameParser.extractPayload([0x02]), throwsFormatException);
    });
  });
}
