import 'surepay_constants.dart';
import 'surepay_message_builder.dart';
import 'surepay_response_parser.dart';
import 'surepay_tcp_client.dart';

export 'surepay_response_parser.dart';
export 'surepay_errors.dart';
export 'surepay_constants.dart';
export 'surepay_tcp_client.dart';

/// High-level SUREPAY terminal service.
/// Wrap this in your payment data layer or use it directly from a use case.
///
/// Usage:
/// ```dart
/// final terminal = SurePayTerminalService(host: '192.168.1.100');
/// await terminal.connect();
/// final result = await terminal.purchase(amount: 25.50);
/// ```
class SurePayTerminalService {
  final SurePayTcpClient _client;

  SurePayTerminalService({
    required String host,
    int port = SurePayConstants.defaultPort,
  }) : _client = SurePayTcpClient(host: host, port: port);

  // Expose for external lifecycle control
  bool get isConnected => _client.isConnected;

  Future<void> connect() => _client.connect();
  Future<void> disconnect() => _client.disconnect();

  // ─── Core commands ──────────────────────────────────────────────────────────

  Future<SurePayResult<ConnectionResponse>> checkConnection() async {
    final bytes = await _send(SurePayMessageBuilder.checkConnection());
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseConnection(bytes);
  }

  Future<SurePayResult<bool>> reinitialize() async {
    final bytes = await _send(SurePayMessageBuilder.reinitialization());
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseSimple(bytes);
  }

  Future<SurePayResult<TerminalInfoResponse>> getTerminalInfo() async {
    final bytes = await _send(SurePayMessageBuilder.getTerminalInfo());
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTerminalInfo(bytes);
  }

  // ─── Transactions ───────────────────────────────────────────────────────────

  Future<SurePayResult<TransactionResponse>> purchase({
    required double amount,
    String? clientReference,
  }) async {
    final msg = clientReference != null
        ? SurePayMessageBuilder.purchaseWithClientRef(amount, clientReference)
        : SurePayMessageBuilder.performPurchase(amount);
    final bytes = await _send(msg);
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTransaction(bytes);
  }

  Future<SurePayResult<TransactionResponse>> refund({
    required double amount,
    required String referenceNo,
    required DateTime date,
    String? clientReference,
    String? password,
  }) async {
    if (password != null && clientReference != null) {
      final msg = SurePayMessageBuilder.refundWithClientRefPassword(
        amount: amount,
        referenceNo: referenceNo,
        date: date,
        clientRef: clientReference,
        password: password,
      );
      final bytes = await _send(msg);
      if (bytes == null) return const SurePayFailure('Send failed');
      return SurePayResponseParser.parseTransaction(bytes);
    } else if (password != null) {
      final msg = SurePayMessageBuilder.refundPassword(
        amount: amount,
        referenceNo: referenceNo,
        date: date,
        password: password,
      );
      final bytes = await _send(msg);
      if (bytes == null) return const SurePayFailure('Send failed');
      return SurePayResponseParser.parseTransaction(bytes);
    } else if (clientReference != null) {
      final msg = SurePayMessageBuilder.refundWithClientRef(
        amount: amount,
        referenceNo: referenceNo,
        date: date,
        clientRef: clientReference,
      );
      final bytes = await _send(msg);
      if (bytes == null) return const SurePayFailure('Send failed');
      return SurePayResponseParser.parseTransaction(bytes);
    } else {
      final msg = SurePayMessageBuilder.performRefund(
        amount: amount,
        referenceNo: referenceNo,
        date: date,
      );
      final bytes = await _send(msg);
      if (bytes == null) return const SurePayFailure('Send failed');
      return SurePayResponseParser.parseTransaction(bytes);
    }
  }

  Future<SurePayResult<TransactionResponse>> reversal() async {
    final bytes = await _send(SurePayMessageBuilder.performReversal());
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTransaction(bytes);
  }

  Future<SurePayResult<TransactionResponse>> getLastTransaction() async {
    final bytes = await _send(SurePayMessageBuilder.getLastTransaction());
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTransaction(bytes);
  }

  Future<SurePayResult<ReconciliationResponse>> reconciliation() async {
    final bytes = await _send(SurePayMessageBuilder.reconciliation());
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseReconciliation(bytes);
  }

  // ─── Authorization flow ─────────────────────────────────────────────────────

  Future<SurePayResult<TransactionResponse>> authorize({
    required double amount,
  }) async {
    final bytes = await _send(SurePayMessageBuilder.performAuthorization(amount));
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTransaction(bytes);
  }

  Future<SurePayResult<TransactionResponse>> voidAuthorization({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String authCode,
  }) async {
    final msg = SurePayMessageBuilder.authorizationVoid(
      amount: amount,
      referenceNo: referenceNo,
      date: date,
      authCode: authCode,
    );
    final bytes = await _send(msg);
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTransaction(bytes);
  }

  Future<SurePayResult<TransactionResponse>> extendAuthorization({
    required String referenceNo,
    required DateTime date,
    required String authCode,
  }) async {
    final msg = SurePayMessageBuilder.authorizationExtension(
      referenceNo: referenceNo,
      date: date,
      authCode: authCode,
    );
    final bytes = await _send(msg);
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTransaction(bytes);
  }

  Future<SurePayResult<TransactionResponse>> purchaseAdvice({
    required double amount,
    required String referenceNo,
    required DateTime date,
    required String authCode,
    required bool partial,
  }) async {
    final msg = partial
        ? SurePayMessageBuilder.purchaseAdvicePartial(
            amount: amount, referenceNo: referenceNo, date: date, authCode: authCode)
        : SurePayMessageBuilder.purchaseAdviceFull(
            amount: amount, referenceNo: referenceNo, date: date, authCode: authCode);
    final bytes = await _send(msg);
    if (bytes == null) return const SurePayFailure('Send failed');
    return SurePayResponseParser.parseTransaction(bytes);
  }

  // ─── Internal ───────────────────────────────────────────────────────────────

  Future<List<int>?> _send(dynamic msg) async {
    try {
      return await _client.sendAndReceive(msg);
    } on SurePayConnectionException catch (e) {
      // Log e.message in real app
      return null;
    } on SurePayTimeoutException catch (e) {
      return null;
    }
  }
}
