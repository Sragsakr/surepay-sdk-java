import 'surepay_error.dart';

sealed class ReconciliationResult {
  const ReconciliationResult();
}

class ReconciliationSuccess extends ReconciliationResult {
  final int status;
  final String matchedCode;
  final String matchedText;
  const ReconciliationSuccess({required this.status, required this.matchedCode, required this.matchedText});
  @override
  String toString() => 'ReconciliationSuccess(status: $status, code: $matchedCode, text: $matchedText)';
}

class ReconciliationFailure extends ReconciliationResult {
  final SurePayError error;
  const ReconciliationFailure(this.error);
}
