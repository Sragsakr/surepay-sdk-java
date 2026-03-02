import 'surepay_error.dart';

sealed class CheckConnectionResult {
  const CheckConnectionResult();
}

class CheckConnectionSuccess extends CheckConnectionResult {
  const CheckConnectionSuccess();
}

class CheckConnectionFailure extends CheckConnectionResult {
  final SurePayError error;
  const CheckConnectionFailure(this.error);
}
