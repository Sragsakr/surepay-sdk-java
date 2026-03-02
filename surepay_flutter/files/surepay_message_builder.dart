import 'dart:typed_data';
import 'surepay_constants.dart';

/// Builds binary TCP messages following the SUREPAY protocol:
/// STX (0x02) | payload bytes | ETX (0x03)
class SurePayMessageBuilder {
  static Uint8List _wrap(String payload) {
    final bytes = payload.codeUnits;
    final buffer = Uint8List(bytes.length + 2);
    buffer[0] = SurePayConstants.stx;
    buffer.setRange(1, bytes.length + 1, bytes);
    buffer[bytes.length + 1] = SurePayConstants.etx;
    return buffer;
  }

  /// Format amount as 12-digit zero-padded integer string (in halalas/cents)
  /// e.g. 1.00 SAR → "000000000100"
  static String _encodeAmount(double amountInMajor) {
    final cents = (amountInMajor * 100).round();
    return cents.toString().padLeft(12, '0');
  }

  /// Pad client reference to exactly 20 bytes
  static String _encodeClientRef(String ref) {
    if (ref.length > 20) throw ArgumentError('Client reference max 20 chars');
    return ref.padRight(20, '0');
  }

  /// Pad reference number to exactly 12 bytes
  static String _encodeRefNo(String refNo) {
    if (refNo.length > 12) throw ArgumentError('Reference number max 12 chars');
    return refNo.padLeft(12, '0');
  }

  /// Date format: DDMMYYYY (8 bytes)
  static String _encodeDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d$m$y';
  }

  // ─── Request builders ───────────────────────────────────────────────────────

  static Uint8List checkConnection() =>
      _wrap(SurePayConstants.funCheckConnection);

  static Uint8List getLastTransaction() =>
      _wrap(SurePayConstants.funGetLastTransaction);

  static Uint8List performReversal() =>
      _wrap(SurePayConstants.funPerformReversal);

  static Uint8List reinitialization() =>
      _wrap(SurePayConstants.funReinitialization);

  static Uint8List reconciliation() =>
      _wrap(SurePayConstants.funReconciliation);

  static Uint8List getTerminalInfo() =>
      _wrap(SurePayConstants.funGetTerminalInfo);

  static Uint8List performPurchase(double amount) {
    final payload = '${SurePayConstants.funPerformPurchase}${_encodeAmount(amount)}';
    return _wrap(payload);
  }

  static Uint8List purchaseWithClientRef(double amount, String clientRef) {
    final payload =
        '${SurePayConstants.funPurchaseWithClientRef}${_encodeAmount(amount)}${_encodeClientRef(clientRef)}';
    return _wrap(payload);
  }

  static Uint8List performRefund({
    required double amount,
    required String referenceNo,
    required DateTime date,
  }) {
    final payload =
        '${SurePayConstants.funPerformRefund}${_encodeAmount(amount)}${_encodeRefNo(referenceNo)}${_encodeDate(date)}';
    return _wrap(payload);
  }

  static Uint8List refundWithClientRef({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String clientRef,
  }) {
    final payload =
        '${SurePayConstants.funRefundWithClientRef}${_encodeAmount(amount)}${_encodeRefNo(referenceNo)}${_encodeDate(date)}${_encodeClientRef(clientRef)}';
    return _wrap(payload);
  }

  static Uint8List performAuthorization(double amount) {
    final payload = '${SurePayConstants.funAuthorization}${_encodeAmount(amount)}';
    return _wrap(payload);
  }

  static Uint8List authorizationVoid({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String authCode,
  }) {
    final ac = authCode.padLeft(6, '0');
    final payload =
        '${SurePayConstants.funAuthorizationVoid}${_encodeAmount(amount)}${_encodeRefNo(referenceNo)}${_encodeDate(date)}$ac';
    return _wrap(payload);
  }

  static Uint8List authorizationExtension({
    required String referenceNo,
    required DateTime date,
    required String authCode,
  }) {
    final ac = authCode.padLeft(6, '0');
    final payload =
        '${SurePayConstants.funAuthorizationExtension}${_encodeRefNo(referenceNo)}${_encodeDate(date)}$ac';
    return _wrap(payload);
  }

  static Uint8List purchaseAdvicePartial({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String authCode,
  }) {
    final ac = authCode.padLeft(6, '0');
    final payload =
        '${SurePayConstants.funPurchaseAdvicePartial}${_encodeAmount(amount)}${_encodeRefNo(referenceNo)}${_encodeDate(date)}$ac';
    return _wrap(payload);
  }

  static Uint8List purchaseAdviceFull({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String authCode,
  }) {
    final ac = authCode.padLeft(6, '0');
    final payload =
        '${SurePayConstants.funPurchaseAdviceFull}${_encodeAmount(amount)}${_encodeRefNo(referenceNo)}${_encodeDate(date)}$ac';
    return _wrap(payload);
  }

  static Uint8List refundPassword({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String password,
  }) {
    final pw = password.padLeft(5, '0');
    final payload =
        '${SurePayConstants.funRefundPassword}${_encodeAmount(amount)}${_encodeRefNo(referenceNo)}${_encodeDate(date)}$pw';
    return _wrap(payload);
  }

  static Uint8List refundWithClientRefPassword({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String clientRef,
    required String password,
  }) {
    final pw = password.padLeft(5, '0');
    final payload =
        '${SurePayConstants.funRefundWithClientRefPassword}${_encodeAmount(amount)}${_encodeRefNo(referenceNo)}${_encodeDate(date)}${_encodeClientRef(clientRef)}$pw';
    return _wrap(payload);
  }
}
