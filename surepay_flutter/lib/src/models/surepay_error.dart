class SurePayError {
  final int code;
  final String? message;

  const SurePayError(this.code, [this.message]);

  @override
  String toString() => message != null
      ? 'SurePayError(code: $code, message: $message)'
      : 'SurePayError(code: $code)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurePayError &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          message == other.message;

  @override
  int get hashCode => Object.hash(code, message);

  static SurePayError fromCode(int code) {
    final entry = _errorMessages[code];
    if (entry != null) {
      return entry(code);
    }
    if (code >= -59 && code <= -1) {
      return SurePayPosError(code, 'Unknown POS error (code: $code)');
    }
    if (code >= -1011 && code <= -1000) {
      return SurePayIntegrationError(code, 'Unknown integration error (code: $code)');
    }
    return SurePayError(code, 'Unknown error (code: $code)');
  }

  static final Map<int, SurePayError Function(int)> _errorMessages = {
    -1: (c) => SurePayPosError(c, 'Wrong function parameters'),
    -2: (c) => SurePayPosError(c, 'Cancel key pressed'),
    -25: (c) => SurePayPosError(c, 'Cancel swipe or insert'),
    -26: (c) => SurePayPosError(c, 'Timeout swipe or insert'),
    -42: (c) => SurePayPosError(c, 'Function not supported'),
    -43: (c) => SurePayPosError(c, 'Amount not found'),
    -44: (c) => SurePayPosError(c, 'No incoming request'),
    -45: (c) => SurePayPosError(c, 'Confirm amount cancelled'),
    -46: (c) => SurePayPosError(c, 'PIN cancelled'),
    -48: (c) => SurePayPosError(c, 'ICC transaction failed'),
    -49: (c) => SurePayPosError(c, 'Transaction not allowed'),
    -50: (c) => SurePayPosError(c, 'Manual entry not allowed'),
    -51: (c) => SurePayPosError(c, 'Not supported'),
    -52: (c) => SurePayPosError(c, 'No records'),
    -53: (c) => SurePayPosError(c, 'No more action'),
    -54: (c) => SurePayPosError(c, 'No available reversal'),
    -55: (c) => SurePayPosError(c, 'Cannot build reversal'),
    -56: (c) => SurePayPosError(c, 'Reversal timer expired'),
    -58: (c) => SurePayPosError(c, 'Reversal not allowed'),
    -59: (c) => SurePayPosError(c, 'No connection'),
    -1000: (c) => SurePayIntegrationError(c, 'COM port not opened'),
    -1001: (c) => SurePayIntegrationError(c, 'Failed to send data'),
    -1002: (c) => SurePayIntegrationError(c, 'Failed to receive data'),
    -1003: (c) => SurePayIntegrationError(c, 'No available COM ports'),
    -1004: (c) => SurePayIntegrationError(c, 'Invalid COM port'),
    -1005: (c) => SurePayIntegrationError(c, 'Invalid timeout'),
    -1006: (c) => SurePayIntegrationError(c, 'Invalid character set'),
    -1007: (c) => SurePayIntegrationError(c, 'Invalid amount'),
    -1008: (c) => SurePayIntegrationError(c, 'Invalid client reference'),
    -1009: (c) => SurePayIntegrationError(c, 'Invalid reference number'),
    -1010: (c) => SurePayIntegrationError(c, 'Invalid date'),
    -1011: (c) => SurePayIntegrationError(c, 'Invalid auth code'),
  };
}

class SurePayPosError extends SurePayError {
  const SurePayPosError(super.code, [super.message]);

  static const int errWrongFunctionParameters = -1;
  static const int errCancelKeyPressed = -2;
  static const int errCancelSwipeOrInsert = -25;
  static const int errTimeoutSwipeOrInsert = -26;
  static const int errFunNotSupported = -42;
  static const int errAmountNotFound = -43;
  static const int errNoIncomingReq = -44;
  static const int errConfirmAmountCancelled = -45;
  static const int errPinCanceled = -46;
  static const int errIccTrxFailed = -48;
  static const int errTrxNotAllowed = -49;
  static const int errManualEntryNotAllowed = -50;
  static const int errNotSupported = -51;
  static const int errNoRecords = -52;
  static const int errNoMoreAction = -53;
  static const int errNoAvailableReversal = -54;
  static const int errCannotBuildReversal = -55;
  static const int errReversalTimerExpired = -56;
  static const int errReversalNotAllowed = -58;
  static const int errNoConnection = -59;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurePayPosError &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          message == other.message;

  @override
  int get hashCode => Object.hash(code, message);
}

class SurePayIntegrationError extends SurePayError {
  const SurePayIntegrationError(super.code, [super.message]);

  static const int errComPortNotOpened = -1000;
  static const int errFailedToSendData = -1001;
  static const int errFailedToReceiveData = -1002;
  static const int errNoAvailableComPorts = -1003;
  static const int errInvalidComPort = -1004;
  static const int errInvalidTimeout = -1005;
  static const int errInvalidCharacterSet = -1006;
  static const int errInvalidAmount = -1007;
  static const int errInvalidClientReference = -1008;
  static const int errInvalidReferenceNo = -1009;
  static const int errInvalidDate = -1010;
  static const int errInvalidAuthCode = -1011;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurePayIntegrationError &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          message == other.message;

  @override
  int get hashCode => Object.hash(code, message);
}
