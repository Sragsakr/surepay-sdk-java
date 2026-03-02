import 'transaction_response.dart';
import 'surepay_error.dart';

sealed class TransactionResult {
  const TransactionResult();
}

class TransactionSuccess extends TransactionResult {
  final TransactionResponse response;
  const TransactionSuccess(this.response);
}

class TransactionFailure extends TransactionResult {
  final SurePayError error;
  const TransactionFailure(this.error);
}
