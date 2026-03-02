// import 'package:surepay_tcp/surepay_tcp.dart';

// /// ─────────────────────────────────────────────────────────────────
// /// SUREPAY TCP Protocol - Flutter Integration Example
// /// ─────────────────────────────────────────────────────────────────
// ///
// /// How to use in your POS app:
// ///
// /// 1. Add to pubspec.yaml:
// ///    dependencies:
// ///      surepay_tcp:
// ///        path: ./surepay_tcp   # or publish as package
// ///
// /// 2. For Android: no special permissions needed for TCP sockets.
// ///    For Linux POS: also no extra config needed.
// ///
// /// 3. The terminal IP is found on the POS: F1 → Internet → TIP
// ///    Port is always 7070.
// /// ─────────────────────────────────────────────────────────────────

// Future<void> main() async {
//   // ── Setup ──────────────────────────────────────────────────────
//   final repository = SurePayTerminalRepository(
//     host: '192.168.1.100',  // Replace with your terminal IP from TIP section
//     port: 7070,
//   );

//   final purchaseUseCase     = PerformPurchaseUseCase(repository);
//   final refundUseCase       = PerformRefundUseCase(repository);
//   final reversalUseCase     = PerformReversalUseCase(repository);
//   final reconcileUseCase    = PerformReconciliationUseCase(repository);

//   // ── 1. Check connection ────────────────────────────────────────
//   print('Connecting to terminal...');
//   final connected = await repository.connect();
//   if (!connected) {
//     print('❌ Could not connect to terminal');
//     return;
//   }
//   print('✅ Terminal connected');

//   // ── 2. Get terminal info ───────────────────────────────────────
//   final infoResult = await repository.getTerminalInfo();
//   switch (infoResult) {
//     case SurePaySuccess<TerminalInfoResponse>(:final data):
//       print('Terminal: ${data.modelName} | ID: ${data.terminalId}');
//       print('Serial: ${data.serialNumber} | Network: ${data.simOperator}');
//     case SurePayFailure<TerminalInfoResponse>(:final message):
//       print('Could not get terminal info: $message');
//   }

//   // ── 3. Simple purchase ─────────────────────────────────────────
//   print('\n--- Performing purchase of 25.50 SAR ---');
//   final purchaseResult = await purchaseUseCase(amount: 25.50);

//   switch (purchaseResult) {
//     case SurePaySuccess<TransactionResponse>(:final data):
//       if (data.isApproved) {
//         print('✅ APPROVED');
//         print('  PAN:       ${data.maskedPan}');
//         print('  Scheme:    ${data.cardScheme}');
//         print('  Auth Code: ${data.authCode}');
//         print('  Ref No:    ${data.referenceNo}');
//         print('  Amount:    ${data.amount} SAR');
//       } else {
//         print('❌ DECLINED (${data.responseCode})');
//       }
//     case SurePayFailure<TransactionResponse>(:final message, :final errorCode):
//       print('❌ Error $errorCode: $message');
//   }

//   // ── 4. Purchase with client reference ─────────────────────────
//   print('\n--- Purchase with client reference ---');
//   final purchaseWithRef = await purchaseUseCase(
//     amount: 100.00,
//     clientReference: 'ORDER-000123456789',  // Your internal order ID (max 20 chars)
//   );
//   _printTransactionResult(purchaseWithRef);

//   // ── 5. Refund ──────────────────────────────────────────────────
//   print('\n--- Performing refund ---');
//   final refundResult = await refundUseCase(
//     amount: 25.50,
//     referenceNo: '162657000078',
//     originalDate: DateTime(2022, 11, 7),
//   );
//   _printTransactionResult(refundResult);

//   // ── 6. Reversal (undo last transaction) ────────────────────────
//   print('\n--- Performing reversal ---');
//   final reversalResult = await reversalUseCase();
//   _printTransactionResult(reversalResult);

//   // ── 7. Get last transaction ────────────────────────────────────
//   print('\n--- Last transaction ---');
//   final lastTxResult = await repository.getLastTransaction();
//   _printTransactionResult(lastTxResult);

//   // ── 8. End-of-day reconciliation ──────────────────────────────
//   print('\n--- End of day reconciliation ---');
//   final reconcileResult = await reconcileUseCase();
//   switch (reconcileResult) {
//     case SurePaySuccess<ReconciliationResponse>(:final data):
//       print(data.inBalance ? '✅ In Balance' : '⚠️  Out of Balance');
//       print('  Code: ${data.totalsCode} — ${data.totalsText}');
//     case SurePayFailure<ReconciliationResponse>(:final message):
//       print('Reconciliation failed: $message');
//   }

//   // ── 9. Authorization flow (hotel / preauth scenario) ──────────
//   print('\n--- Authorization (preauth) ---');
//   final authResult = await repository.authorize(amount: 500.00);
//   if (authResult is SurePaySuccess<TransactionResponse>) {
//     final auth = authResult.data;
//     print('Authorization: ${auth.authCode} | Ref: ${auth.referenceNo}');

//     // Later: complete with actual amount
//     final adviceResult = await repository.purchaseAdvice(
//       amount: 480.00,  // actual charged amount
//       referenceNo: auth.referenceNo,
//       date: DateTime.now(),
//       authCode: auth.authCode,
//       partial: true,   // use false for full amount
//     );
//     _printTransactionResult(adviceResult);
//   }

//   // ── Cleanup ────────────────────────────────────────────────────
//   await repository.disconnect();
//   print('\nDisconnected from terminal.');
// }

// void _printTransactionResult(SurePayResult<TransactionResponse> result) {
//   switch (result) {
//     case SurePaySuccess<TransactionResponse>(:final data):
//       final status = switch (data.status) {
//         TransactionStatus.approved => '✅ APPROVED',
//         TransactionStatus.declined => '❌ DECLINED',
//         TransactionStatus.voided   => '↩️  VOIDED',
//         TransactionStatus.unknown  => '❓ UNKNOWN',
//       };
//       print('$status — ${data.cardScheme} ${data.maskedPan} | '
//             'Auth: ${data.authCode} | Ref: ${data.referenceNo} | '
//             'Amount: ${data.amount}');
//     case SurePayFailure<TransactionResponse>(:final message, :final errorCode):
//       print('Error${errorCode != null ? " ($errorCode)" : ""}: $message');
//   }
// }

// /// ─────────────────────────────────────────────────────────────────
// /// CUBIT/BLOC usage example (for state management)
// /// ─────────────────────────────────────────────────────────────────
// ///
// /// class PaymentCubit extends Cubit<PaymentState> {
// ///   final PerformPurchaseUseCase _purchaseUseCase;
// ///
// ///   PaymentCubit(this._purchaseUseCase) : super(PaymentIdle());
// ///
// ///   Future<void> charge(double amount, String orderId) async {
// ///     emit(PaymentProcessing());
// ///     final result = await _purchaseUseCase(
// ///       amount: amount,
// ///       clientReference: orderId,
// ///     );
// ///     switch (result) {
// ///       case SurePaySuccess(:final data) when data.isApproved:
// ///         emit(PaymentApproved(data));
// ///       case SurePaySuccess(:final data):
// ///         emit(PaymentDeclined(data.responseCode));
// ///       case SurePayFailure(:final message):
// ///         emit(PaymentError(message));
// ///     }
// ///   }
// /// }
