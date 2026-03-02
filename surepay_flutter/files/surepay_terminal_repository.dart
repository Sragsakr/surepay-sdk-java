// import '../../device/surepay/surepay_terminal_service.dart';
// import '../../domain/repositories/payment_terminal_repository.dart';

// class SurePayTerminalRepository implements PaymentTerminalRepository {
//   final SurePayTerminalService _service;

//   SurePayTerminalRepository({required String host, int port = 7070})
//       : _service = SurePayTerminalService(host: host, port: port);

//   @override
//   bool get isConnected => _service.isConnected;

//   @override
//   Future<bool> connect() async {
//     try {
//       await _service.connect();
//       final result = await _service.checkConnection();
//       return result is SurePaySuccess;
//     } catch (_) {
//       return false;
//     }
//   }

//   @override
//   Future<void> disconnect() => _service.disconnect();

//   @override
//   Future<SurePayResult<TransactionResponse>> purchase({
//     required double amount,
//     String? clientReference,
//   }) => _service.purchase(amount: amount, clientReference: clientReference);

//   @override
//   Future<SurePayResult<TransactionResponse>> refund({
//     required double amount,
//     required String referenceNo,
//     required DateTime date,
//     String? clientReference,
//     String? password,
//   }) => _service.refund(
//         amount: amount,
//         referenceNo: referenceNo,
//         date: date,
//         clientReference: clientReference,
//         password: password,
//       );

//   @override
//   Future<SurePayResult<TransactionResponse>> reversal() => _service.reversal();

//   @override
//   Future<SurePayResult<TransactionResponse>> getLastTransaction() =>
//       _service.getLastTransaction();

//   @override
//   Future<SurePayResult<ReconciliationResponse>> reconciliation() =>
//       _service.reconciliation();

//   @override
//   Future<SurePayResult<TerminalInfoResponse>> getTerminalInfo() =>
//       _service.getTerminalInfo();

//   @override
//   Future<SurePayResult<TransactionResponse>> authorize({required double amount}) =>
//       _service.authorize(amount: amount);

//   @override
//   Future<SurePayResult<TransactionResponse>> voidAuthorization({
//     required double amount,
//     required String referenceNo,
//     required DateTime date,
//     required String authCode,
//   }) => _service.voidAuthorization(
//         amount: amount,
//         referenceNo: referenceNo,
//         date: date,
//         authCode: authCode,
//       );
// }
