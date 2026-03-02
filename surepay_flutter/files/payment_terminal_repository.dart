// import '../../device/surepay/surepay_terminal_service.dart';

// /// Abstract contract for a payment terminal.
// /// Implement this for SurePay or any other terminal brand.
// abstract class PaymentTerminalRepository {
//   Future<bool> connect();
//   Future<void> disconnect();
//   bool get isConnected;

//   Future<SurePayResult<TransactionResponse>> purchase({
//     required double amount,
//     String? clientReference,
//   });

//   Future<SurePayResult<TransactionResponse>> refund({
//     required double amount,
//     required String referenceNo,
//     required DateTime date,
//     String? clientReference,
//     String? password,
//   });

//   Future<SurePayResult<TransactionResponse>> reversal();
//   Future<SurePayResult<TransactionResponse>> getLastTransaction();
//   Future<SurePayResult<ReconciliationResponse>> reconciliation();
//   Future<SurePayResult<TerminalInfoResponse>> getTerminalInfo();

//   Future<SurePayResult<TransactionResponse>> authorize({required double amount});
//   Future<SurePayResult<TransactionResponse>> voidAuthorization({
//     required double amount,
//     required String referenceNo,
//     required DateTime date,
//     required String authCode,
//   });
// }
