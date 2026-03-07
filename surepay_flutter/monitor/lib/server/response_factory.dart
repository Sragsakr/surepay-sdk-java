import 'dart:math';

import '../models/traffic_entry.dart';

/// Generates simulated SurePay terminal responses.
class ResponseFactory {
  static final _rng = Random();

  /// Build a complete response payload (without STX/ETX) for [functionId].
  /// In auto mode this returns an instant success response.
  /// The response format is: functionId + inner payload.
  static String buildAutoResponse(String functionId, String requestPayload) {
    if (FunctionNames.simpleFunctions.contains(functionId)) {
      return '${functionId}0'; // "0" = success
    }
    if (FunctionNames.reconciliationFunctions.contains(functionId)) {
      return '${functionId}0003|In Balance';
    }
    if (FunctionNames.terminalInfoFunctions.contains(functionId)) {
      return '${functionId}0 VEGA3000|2386300060647280|000315194814449|-1';
    }
    // Transaction-based functions
    return '$functionId${_successTransaction(requestPayload)}';
  }

  /// Build an error response payload.
  static String buildErrorResponse(String functionId, int errorCode) {
    return '$functionId$errorCode';
  }

  /// Build a response from editable fields.
  static String buildCustomTransactionResponse(
    String functionId, {
    required int status,
    required String maskedPan,
    required String schemeName,
    required String dateTime,
    required String authCode,
    required String responseCode,
    required String referenceNo,
    required String merchantId,
    required String amount,
    required String terminalId,
  }) {
    final fields = [
      maskedPan,
      schemeName,
      dateTime,
      authCode,
      responseCode,
      referenceNo,
      merchantId,
      amount,
      terminalId,
    ].join('|');
    return '$functionId$status $fields';
  }

  static String buildCustomReconciliationResponse(
    String functionId, {
    required int status,
    required String matchedCode,
    required String matchedText,
  }) {
    return '$functionId$status$matchedCode|$matchedText';
  }

  static String buildCustomTerminalInfoResponse(
    String functionId, {
    required String modelName,
    required String terminalId,
    required String serialNumber,
    required String simMnc,
  }) {
    final fields = [modelName, terminalId, serialNumber, simMnc].join('|');
    return '${functionId}0 $fields';
  }

  /// Default editable fields for a transaction response.
  static Map<String, String> defaultTransactionFields(String requestPayload) {
    final rrn = List.generate(12, (_) => _rng.nextInt(10)).join();
    // Amount comes as 12-digit raw (e.g. "000000000001" = 0.01).
    // Per spec, the response uses human-readable format (e.g. "0.01").
    String amount = '10.00';
    if (requestPayload.length >= 12) {
      final raw = requestPayload.substring(0, 12);
      final cents = int.tryParse(raw) ?? 1000;
      amount = (cents / 100).toStringAsFixed(2);
    }
    final pan = '506968******${_rng.nextInt(9000) + 1000}';
    return {
      'status': '0',
      'maskedPan': pan,
      'schemeName': 'mada',
      'dateTime': _nowFormatted(),
      'authCode': '${_rng.nextInt(900000) + 100000}',
      'responseCode': '000',
      'referenceNo': rrn,
      'merchantId': '${_rng.nextInt(900000000) + 100000000000}',
      'amount': amount,
      'terminalId': '${_rng.nextInt(9000000000) + 1000000000000}',
    };
  }

  static Map<String, String> defaultReconciliationFields() {
    return {
      'status': '0',
      'matchedCode': '003',
      'matchedText': 'In Balance',
    };
  }

  static Map<String, String> defaultTerminalInfoFields() {
    return {
      'modelName': 'VEGA3000',
      'terminalId': '2386300060647280',
      'serialNumber': '000315194814449',
      'simMnc': '-1',
    };
  }

  static String _successTransaction(String requestPayload) {
    final f = defaultTransactionFields(requestPayload);
    final fields = [
      f['maskedPan'],
      f['schemeName'],
      f['dateTime'],
      f['authCode'],
      f['responseCode'],
      f['referenceNo'],
      f['merchantId'],
      f['amount'],
      f['terminalId'],
    ].join('|');
    return '${f['status']} $fields';
  }

  /// Format: YYMMDDHHmmss (e.g. "220328162707") per spec sample.
  static String _nowFormatted() {
    final now = DateTime.now();
    return '${(now.year % 100).toString().padLeft(2, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }
}
