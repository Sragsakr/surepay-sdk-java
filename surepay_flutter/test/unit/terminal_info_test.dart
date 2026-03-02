import 'package:flutter_test/flutter_test.dart';
import 'package:surepay_sdk/src/protocol/response_parser.dart';
import 'package:surepay_sdk/surepay_sdk.dart';

void main() {
  group('ResponseParser.parseTerminalInfoResponse', () {
    test('returns TerminalInfo for valid payload', () {
      final result = ResponseParser.parseTerminalInfoResponse('0 model|tid|serial|42');
      expect(result.modelName, 'model');
      expect(result.terminalId, 'tid');
      expect(result.serialNumber, 'serial');
      expect(result.simMnc, 42);
    });

    test('parses simMnc as integer', () {
      final result = ResponseParser.parseTerminalInfoResponse('0 a|b|c|0');
      expect(result.simMnc, 0);
    });

    test('throws SurePayIntegrationError for empty payload', () {
      expect(
        () => ResponseParser.parseTerminalInfoResponse(''),
        throwsA(isA<SurePayIntegrationError>()),
      );
    });

    test('throws when fields after space are not 4 pipe-separated values', () {
      expect(
        () => ResponseParser.parseTerminalInfoResponse('0 a|b'),
        throwsA(isA<SurePayIntegrationError>()),
      );
    });

    test('throws when simMnc is not a number', () {
      expect(
        () => ResponseParser.parseTerminalInfoResponse('0 a|b|c|abc'),
        throwsA(isA<SurePayIntegrationError>()),
      );
    });
  });
}
