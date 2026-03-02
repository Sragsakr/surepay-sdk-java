import 'dart:async';
import 'dart:convert';

import '../models/check_connection_result.dart';
import '../models/reconciliation_result.dart';
import '../models/surepay_error.dart';
import '../models/terminal_info.dart';
import '../models/transaction_result.dart';
import '../protocol/frame.dart';
import '../protocol/response_parser.dart';
import '../validation/request_validator.dart';
import '../logging/verbose_logger.dart';
import 'transport.dart';

class SurePayClient {
  final String _host;
  final int _port;
  final Duration _timeout;
  late final Transport _transport;
  late final VerboseLogger _logger;

  SurePayClient({
    required String host,
    required int port,
    Duration timeout = const Duration(seconds: 90),
    bool verbose = false,
    void Function(String)? logSink,
    Transport? transportForTesting,
  })  : _host = host,
        _port = port,
        _timeout = timeout {
    _logger = VerboseLogger(enabled: verbose, logSink: logSink);
    _transport = transportForTesting ?? SocketTransport(_logger);
  }

  Future<void> connect() async {
    await _transport.close();
    await _transport.connect(_host, _port, _timeout);
  }

  Future<void> disconnect() async {
    await _transport.close();
  }

  Future<CheckConnectionResult> checkConnection({Duration? timeout}) async {
    final payload = await _executeCommand(FunctionId.checkConnection, '', timeout);
    if (payload == '0') {
      return const CheckConnectionSuccess();
    }
    final code = int.tryParse(payload) ?? -59;
    return CheckConnectionFailure(SurePayError.fromCode(code));
  }

  Future<void> reinitialize({Duration? timeout}) async {
    final payload = await _executeCommand(FunctionId.reinitialization, '', timeout);
    if (payload != '0') {
      final code = int.tryParse(payload) ?? -59;
      throw SurePayError.fromCode(code);
    }
    await _transport.close();
    await _transport.connect(_host, _port, _timeout);
  }

  Future<TransactionResult> performPurchase(String amount, {Duration? timeout}) async {
    final errorCode = RequestValidator.validateAmount(amount);
    if (errorCode != null) {
      return TransactionFailure(SurePayError.fromCode(errorCode));
    }
    try {
      final payload = await _executeCommand(FunctionId.purchase, amount, timeout);
      return ResponseParser.parseTransactionResponse(payload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performPurchaseWithClientReference(
    String amount,
    String clientReference, {
    Duration? timeout,
  }) async {
    final amountError = RequestValidator.validateAmount(amount);
    if (amountError != null) {
      return TransactionFailure(SurePayError.fromCode(amountError));
    }
    final clientRefError = RequestValidator.validateClientReference(clientReference);
    if (clientRefError != null) {
      return TransactionFailure(SurePayError.fromCode(clientRefError));
    }
    final payload = amount + clientReference.padRight(20);
    try {
      final responsePayload = await _executeCommand(
        FunctionId.purchaseWithClientRef,
        payload,
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> getLastTransaction({Duration? timeout}) async {
    try {
      final payload = await _executeCommand(FunctionId.getLastTransaction, '', timeout);
      return ResponseParser.parseTransactionResponse(payload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performReversal({Duration? timeout}) async {
    try {
      final payload = await _executeCommand(FunctionId.reversal, '', timeout);
      return ResponseParser.parseTransactionResponse(payload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performRefund({
    required String amount,
    required String referenceNo,
    required String date,
    Duration? timeout,
  }) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    try {
      final responsePayload = await _executeCommand(FunctionId.refund, amount + referenceNo + date, timeout);
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performRefundWithClientReference({
    required String amount,
    required String referenceNo,
    required String date,
    required String clientReference,
    Duration? timeout,
  }) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    final clientRefErr = RequestValidator.validateClientReference(clientReference);
    if (clientRefErr != null) return TransactionFailure(SurePayError.fromCode(clientRefErr));
    try {
      final responsePayload = await _executeCommand(
        FunctionId.refundWithClientRef,
        amount + referenceNo + date + clientReference.padRight(20),
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performRefundWithPassword({
    required String amount,
    required String referenceNo,
    required String date,
    required String password,
    Duration? timeout,
  }) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    final pwErr = RequestValidator.validatePassword(password);
    if (pwErr != null) return TransactionFailure(SurePayError.fromCode(pwErr));
    try {
      final responsePayload = await _executeCommand(
        FunctionId.refundWithPassword,
        amount + referenceNo + date + password,
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performRefundWithClientReferenceAndPassword({
    required String amount,
    required String referenceNo,
    required String date,
    required String clientReference,
    required String password,
    Duration? timeout,
  }) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    final clientRefErr = RequestValidator.validateClientReference(clientReference);
    if (clientRefErr != null) return TransactionFailure(SurePayError.fromCode(clientRefErr));
    final pwErr = RequestValidator.validatePassword(password);
    if (pwErr != null) return TransactionFailure(SurePayError.fromCode(pwErr));
    try {
      final responsePayload = await _executeCommand(
        FunctionId.refundWithClientRefAndPassword,
        amount + referenceNo + date + clientReference.padRight(20) + password,
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<ReconciliationResult> performReconciliation({Duration? timeout}) async {
    try {
      final payload = await _executeCommand(FunctionId.reconciliation, '', timeout);
      return ResponseParser.parseReconciliationResponse(payload);
    } on SurePayError catch (e) {
      return ReconciliationFailure(e);
    }
  }

  Future<TerminalInfo> getTerminalInfo({Duration? timeout}) async {
    final payload = await _executeCommand(FunctionId.terminalInfo, '', timeout);
    return ResponseParser.parseTerminalInfoResponse(payload);
  }

  Future<TransactionResult> performAuthorization(String amount, {Duration? timeout}) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    try {
      final payload = await _executeCommand(FunctionId.authorization, amount, timeout);
      return ResponseParser.parseTransactionResponse(payload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performAuthorizationVoid({
    required String amount,
    required String referenceNo,
    required String date,
    required String authCode,
    Duration? timeout,
  }) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    final authErr = RequestValidator.validateAuthCode(authCode);
    if (authErr != null) return TransactionFailure(SurePayError.fromCode(authErr));
    try {
      final responsePayload = await _executeCommand(
        FunctionId.authorizationVoid,
        amount + referenceNo + date + authCode,
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performAuthorizationExtension({
    required String referenceNo,
    required String date,
    required String authCode,
    Duration? timeout,
  }) async {
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    final authErr = RequestValidator.validateAuthCode(authCode);
    if (authErr != null) return TransactionFailure(SurePayError.fromCode(authErr));
    try {
      final responsePayload = await _executeCommand(
        FunctionId.authorizationExtension,
        referenceNo + date + authCode,
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performPurchaseAdvicePartial({
    required String amount,
    required String referenceNo,
    required String date,
    required String authCode,
    Duration? timeout,
  }) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    final authErr = RequestValidator.validateAuthCode(authCode);
    if (authErr != null) return TransactionFailure(SurePayError.fromCode(authErr));
    try {
      final responsePayload = await _executeCommand(
        FunctionId.purchaseAdvicePartial,
        amount + referenceNo + date + authCode,
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<TransactionResult> performPurchaseAdviceFull({
    required String amount,
    required String referenceNo,
    required String date,
    required String authCode,
    Duration? timeout,
  }) async {
    final amountErr = RequestValidator.validateAmount(amount);
    if (amountErr != null) return TransactionFailure(SurePayError.fromCode(amountErr));
    final refErr = RequestValidator.validateReferenceNo(referenceNo);
    if (refErr != null) return TransactionFailure(SurePayError.fromCode(refErr));
    final dateErr = RequestValidator.validateDate(date);
    if (dateErr != null) return TransactionFailure(SurePayError.fromCode(dateErr));
    final authErr = RequestValidator.validateAuthCode(authCode);
    if (authErr != null) return TransactionFailure(SurePayError.fromCode(authErr));
    try {
      final responsePayload = await _executeCommand(
        FunctionId.purchaseAdviceFull,
        amount + referenceNo + date + authCode,
        timeout,
      );
      return ResponseParser.parseTransactionResponse(responsePayload);
    } on SurePayError catch (e) {
      return TransactionFailure(e);
    }
  }

  Future<String> _executeCommand(String functionId, String payload, Duration? timeout) async {
    if (!_transport.isConnected) {
      throw SurePayError.fromCode(-1000);
    }
    final frameBytes = FrameBuilder.build(functionId, payload);
    _logger.logRequest(functionId, payload);
    final effectiveTimeout = timeout ?? _timeout;
    final response = await _transport.sendAndReceive(frameBytes, effectiveTimeout);
    final body = FrameParser.extractPayload(utf8.encode(response));
    return body.length > 4 ? body.substring(4) : '';
  }
}
