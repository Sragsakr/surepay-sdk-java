import 'dart:convert';

const int stx = 0x02;
const int etx = 0x03;

abstract class FunctionId {
  static const String checkConnection = '0001';
  static const String getLastTransaction = '0002';
  static const String reversal = '0003';
  static const String refund = '0004';
  static const String purchase = '0005';
  static const String purchaseWithClientRef = '0006';
  static const String reinitialization = '0007';
  static const String reconciliation = '0008';
  static const String refundWithClientRef = '0009';
  static const String terminalInfo = '0010';
  static const String authorization = '0011';
  static const String authorizationVoid = '0012';
  static const String authorizationExtension = '0013';
  static const String purchaseAdvicePartial = '0014';
  static const String purchaseAdviceFull = '0015';
  static const String refundWithPassword = '0017';
  static const String refundWithClientRefAndPassword = '0018';
}

class FrameBuilder {
  static List<int> build(String functionId, [String payload = '']) {
    final body = functionId + payload;
    final bodyBytes = utf8.encode(body);
    return [stx, ...bodyBytes, etx];
  }
}

class FrameParser {
  static String extractPayload(List<int> rawBytes) {
    if (rawBytes.isEmpty) {
      throw ArgumentError('Raw bytes cannot be empty');
    }
    if (rawBytes.first != stx) {
      throw const FormatException('Missing STX at start of frame');
    }
    if (rawBytes.last != etx) {
      throw const FormatException('Missing ETX at end of frame');
    }
    if (rawBytes.length < 2) {
      throw const FormatException('Frame too short');
    }
    final payloadBytes = rawBytes.sublist(1, rawBytes.length - 1);
    return utf8.decode(payloadBytes);
  }
}
