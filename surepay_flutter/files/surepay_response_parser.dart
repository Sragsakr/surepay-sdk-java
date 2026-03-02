import 'surepay_constants.dart';
import 'surepay_errors.dart';

// ─── Result wrapper ──────────────────────────────────────────────────────────

sealed class SurePayResult<T> {
  const SurePayResult();
}

class SurePaySuccess<T> extends SurePayResult<T> {
  final T data;
  const SurePaySuccess(this.data);
}

class SurePayFailure<T> extends SurePayResult<T> {
  final String message;
  final int? errorCode;
  const SurePayFailure(this.message, {this.errorCode});
}

// ─── Response models ─────────────────────────────────────────────────────────

class ConnectionResponse {
  final bool isConnected;
  const ConnectionResponse({required this.isConnected});
}

class TransactionResponse {
  final TransactionStatus status;
  final String maskedPan;
  final String cardScheme;
  final String dateTime;
  final String authCode;
  final String responseCode;
  final String referenceNo;
  final String merchantId;
  final String amount;
  final String terminalId;

  const TransactionResponse({
    required this.status,
    required this.maskedPan,
    required this.cardScheme,
    required this.dateTime,
    required this.authCode,
    required this.responseCode,
    required this.referenceNo,
    required this.merchantId,
    required this.amount,
    required this.terminalId,
  });

  bool get isApproved => status == TransactionStatus.approved;

  @override
  String toString() =>
      'TransactionResponse(status: $status, pan: $maskedPan, '
      'scheme: $cardScheme, amount: $amount, ref: $referenceNo)';
}

class ReconciliationResponse {
  final bool isApproved;
  final String totalsCode;
  final String totalsText;
  const ReconciliationResponse({
    required this.isApproved,
    required this.totalsCode,
    required this.totalsText,
  });
  bool get inBalance => totalsCode == '003';
}

class TerminalInfoResponse {
  final String modelName;
  final String terminalId;
  final String serialNumber;
  final String simMnc;
  const TerminalInfoResponse({
    required this.modelName,
    required this.terminalId,
    required this.serialNumber,
    required this.simMnc,
  });
  String get simOperator {
    switch (simMnc) {
      case '01': return 'STC';
      case '03': return 'Mobily';
      case '04': return 'Zain';
      case '06': return 'Lebara';
      case '-1': return 'WiFi/Ethernet';
      default:   return 'Unknown ($simMnc)';
    }
  }
}

// ─── Parser ──────────────────────────────────────────────────────────────────

class SurePayResponseParser {
  /// Strip STX/ETX bytes and return the inner ASCII string.
  static String? unwrap(List<int> bytes) {
    if (bytes.length < 3) return null;
    if (bytes.first != SurePayConstants.stx) return null;
    if (bytes.last != SurePayConstants.etx) return null;
    return String.fromCharCodes(bytes.sublist(1, bytes.length - 1));
  }

  /// Detect and surface POS / Integration errors from a raw response string.
  static SurePayFailure<T>? _tryParseError<T>(String raw) {
    final code = int.tryParse(raw.trim());
    if (code == null || code >= 0) return null;

    final posErr = SurePayPosError.fromCode(code);
    if (posErr != null) {
      return SurePayFailure(posErr.message, errorCode: code);
    }
    final intErr = SurePayIntegrationError.fromCode(code);
    if (intErr != null) {
      return SurePayFailure(intErr.message, errorCode: code);
    }
    return SurePayFailure('Terminal error: $code', errorCode: code);
  }

  // ── Specific parsers ────────────────────────────────────────────────────────

  static SurePayResult<ConnectionResponse> parseConnection(List<int> bytes) {
    final raw = unwrap(bytes);
    if (raw == null) return const SurePayFailure('Invalid response frame');

    final err = _tryParseError<ConnectionResponse>(raw);
    if (err != null) return err;

    return SurePaySuccess(ConnectionResponse(isConnected: raw.trim() == '0'));
  }

  static SurePayResult<TransactionResponse> parseTransaction(List<int> bytes) {
    final raw = unwrap(bytes);
    if (raw == null) return const SurePayFailure('Invalid response frame');

    final err = _tryParseError<TransactionResponse>(raw);
    if (err != null) return err;

    final parts = raw.split(SurePayConstants.fieldSeparator);
    if (parts.length < 10) {
      return SurePayFailure('Malformed transaction response: $raw');
    }

    return SurePaySuccess(TransactionResponse(
      status:       parseTransactionStatus(parts[0]),
      maskedPan:    parts[1],
      cardScheme:   parts[2],
      dateTime:     parts[3],
      authCode:     parts[4],
      responseCode: parts[5],
      referenceNo:  parts[6],
      merchantId:   parts[7],
      amount:       parts[8],
      terminalId:   parts[9],
    ));
  }

  static SurePayResult<ReconciliationResponse> parseReconciliation(List<int> bytes) {
    final raw = unwrap(bytes);
    if (raw == null) return const SurePayFailure('Invalid response frame');

    final err = _tryParseError<ReconciliationResponse>(raw);
    if (err != null) return err;

    final parts = raw.split(SurePayConstants.fieldSeparator);
    if (parts.length < 3) {
      return SurePayFailure('Malformed reconciliation response: $raw');
    }

    return SurePaySuccess(ReconciliationResponse(
      isApproved:  parts[0] == '0',
      totalsCode:  parts[1],
      totalsText:  parts[2],
    ));
  }

  static SurePayResult<TerminalInfoResponse> parseTerminalInfo(List<int> bytes) {
    final raw = unwrap(bytes);
    if (raw == null) return const SurePayFailure('Invalid response frame');

    final err = _tryParseError<TerminalInfoResponse>(raw);
    if (err != null) return err;

    final parts = raw.split(SurePayConstants.fieldSeparator);
    if (parts.length < 5) {
      return SurePayFailure('Malformed terminal info response: $raw');
    }

    return SurePaySuccess(TerminalInfoResponse(
      modelName:    parts[1],
      terminalId:   parts[2],
      serialNumber: parts[3],
      simMnc:       parts[4],
    ));
  }

  static SurePayResult<bool> parseSimple(List<int> bytes) {
    final raw = unwrap(bytes);
    if (raw == null) return const SurePayFailure('Invalid response frame');

    final err = _tryParseError<bool>(raw);
    if (err != null) return err;

    return SurePaySuccess(raw.trim() == '0');
  }
}
