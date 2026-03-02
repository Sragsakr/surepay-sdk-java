/// POS Hardware Error Codes
enum SurePayPosError {
  errWrongFunctionParameters(-1),
  errCancelKeyPressed(-2),
  errCancelSwipeOrInsert(-25),
  errTimeoutSwipeOrInsert(-26),
  errFunNotSupported(-42),
  errAmountNotFound(-43),
  errNoIncomingReq(-44),
  errConfirmAmountCanceled(-45),
  errPinCanceled(-46),
  errIccTrxFailed(-48),
  errTrxNotAllowed(-49),
  errManualEntryNotAllowed(-50),
  errNotSupported(-51),
  errNoRecords(-52),
  errNoMoreAction(-53),
  errNoAvailableReversal(-54),
  errCannotBuildReversal(-55),
  errReversalTimerExpired(-56),
  errReversalNotAllowed(-58),
  errNoConnection(-59);

  final int code;
  const SurePayPosError(this.code);

  static SurePayPosError? fromCode(int code) {
    for (final e in values) {
      if (e.code == code) return e;
    }
    return null;
  }

  String get message {
    switch (this) {
      case errWrongFunctionParameters: return 'Wrong function parameters';
      case errCancelKeyPressed:        return 'Cancel key pressed';
      case errCancelSwipeOrInsert:     return 'Card swipe/insert cancelled';
      case errTimeoutSwipeOrInsert:    return 'Timeout on card swipe/insert';
      case errFunNotSupported:         return 'Function not supported';
      case errAmountNotFound:          return 'Amount not found';
      case errNoIncomingReq:           return 'No incoming request';
      case errConfirmAmountCanceled:   return 'Amount confirmation cancelled';
      case errPinCanceled:             return 'PIN entry cancelled';
      case errIccTrxFailed:            return 'ICC transaction failed';
      case errTrxNotAllowed:           return 'Transaction not allowed';
      case errManualEntryNotAllowed:   return 'Manual entry not allowed';
      case errNotSupported:            return 'Operation not supported';
      case errNoRecords:               return 'No records found';
      case errNoMoreAction:            return 'No more action available';
      case errNoAvailableReversal:     return 'No reversal available';
      case errCannotBuildReversal:     return 'Cannot build reversal';
      case errReversalTimerExpired:    return 'Reversal timer expired';
      case errReversalNotAllowed:      return 'Reversal not allowed';
      case errNoConnection:            return 'No connection to host';
    }
  }
}

/// Integration / TCP Error Codes
enum SurePayIntegrationError {
  errComPortNotOpened(-1000),
  errFailedToSendData(-1001),
  errFailedToReceiveData(-1002),
  errNoAvailableComPorts(-1003),
  errInvalidComPort(-1004),
  errInvalidTimeout(-1005),
  errInvalidCharacterSet(-1006),
  errInvalidAmount(-1007),
  errInvalidClientReference(-1008),
  errInvalidReferenceNo(-1009),
  errInvalidDate(-1010),
  errInvalidAuthCode(-1011);

  final int code;
  const SurePayIntegrationError(this.code);

  static SurePayIntegrationError? fromCode(int code) {
    for (final e in values) {
      if (e.code == code) return e;
    }
    return null;
  }

  String get message {
    switch (this) {
      case errComPortNotOpened:      return 'COM port not opened';
      case errFailedToSendData:      return 'Failed to send data to terminal';
      case errFailedToReceiveData:   return 'Failed to receive data from terminal';
      case errNoAvailableComPorts:   return 'No available COM ports';
      case errInvalidComPort:        return 'Invalid COM port';
      case errInvalidTimeout:        return 'Invalid timeout value';
      case errInvalidCharacterSet:   return 'Invalid character set';
      case errInvalidAmount:         return 'Invalid amount';
      case errInvalidClientReference:return 'Invalid client reference';
      case errInvalidReferenceNo:    return 'Invalid reference number';
      case errInvalidDate:           return 'Invalid date format';
      case errInvalidAuthCode:       return 'Invalid authorization code';
    }
  }
}
