// import '../../device/surepay/surepay_terminal_service.dart';
// import '../repositories/payment_terminal_repository.dart';

// class PerformPurchaseUseCase {
//   final PaymentTerminalRepository _repository;
//   const PerformPurchaseUseCase(this._repository);

//   Future<SurePayResult<TransactionResponse>> call({
//     required double amount,
//     String? clientReference,
//   }) async {
//     if (amount <= 0) {
//       return const SurePayFailure('Amount must be greater than 0');
//     }
//     if (!_repository.isConnected) {
//       final connected = await _repository.connect();
//       if (!connected) {
//         return const SurePayFailure('Failed to connect to payment terminal');
//       }
//     }
//     return _repository.purchase(amount: amount, clientReference: clientReference);
//   }
// }

// class PerformRefundUseCase {
//   final PaymentTerminalRepository _repository;
//   const PerformRefundUseCase(this._repository);

//   Future<SurePayResult<TransactionResponse>> call({
//     required double amount,
//     required String referenceNo,
//     required DateTime originalDate,
//     String? clientReference,
//     String? password,
//   }) async {
//     if (amount <= 0) {
//       return const SurePayFailure('Refund amount must be greater than 0');
//     }
//     if (!_repository.isConnected) {
//       final connected = await _repository.connect();
//       if (!connected) {
//         return const SurePayFailure('Failed to connect to payment terminal');
//       }
//     }
//     return _repository.refund(
//       amount: amount,
//       referenceNo: referenceNo,
//       date: originalDate,
//       clientReference: clientReference,
//       password: password,
//     );
//   }
// }

// class PerformReversalUseCase {
//   final PaymentTerminalRepository _repository;
//   const PerformReversalUseCase(this._repository);

//   Future<SurePayResult<TransactionResponse>> call() async {
//     if (!_repository.isConnected) {
//       final connected = await _repository.connect();
//       if (!connected) {
//         return const SurePayFailure('Failed to connect to payment terminal');
//       }
//     }
//     return _repository.reversal();
//   }
// }

// class PerformReconciliationUseCase {
//   final PaymentTerminalRepository _repository;
//   const PerformReconciliationUseCase(this._repository);

//   Future<SurePayResult<ReconciliationResponse>> call() async {
//     if (!_repository.isConnected) {
//       final connected = await _repository.connect();
//       if (!connected) {
//         return const SurePayFailure('Failed to connect to payment terminal');
//       }
//     }
//     return _repository.reconciliation();
//   }
// }
