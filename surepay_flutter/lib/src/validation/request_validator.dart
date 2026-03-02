class RequestValidator {
  static const int _errInvalidAmount = -1007;
  static const int _errInvalidClientReference = -1008;
  static const int _errInvalidReferenceNo = -1009;
  static const int _errInvalidDate = -1010;
  static const int _errInvalidAuthCode = -1011;
  static const int _errInvalidPassword = -1005;

  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  static int? validateAmount(String amount) {
    if (amount.length != 12 || !_digitsOnly.hasMatch(amount)) {
      return _errInvalidAmount;
    }
    return null;
  }

  static int? validateClientReference(String clientRef) {
    if (clientRef.isEmpty || clientRef.length > 20) {
      return _errInvalidClientReference;
    }
    return null;
  }

  static int? validateReferenceNo(String referenceNo) {
    if (referenceNo.length != 12 || !_digitsOnly.hasMatch(referenceNo)) {
      return _errInvalidReferenceNo;
    }
    return null;
  }

  static int? validateDate(String date) {
    if (date.length != 8 || !_digitsOnly.hasMatch(date)) {
      return _errInvalidDate;
    }
    final dd = int.tryParse(date.substring(0, 2));
    final mm = int.tryParse(date.substring(2, 4));
    if (dd == null || mm == null || dd < 1 || dd > 31 || mm < 1 || mm > 12) {
      return _errInvalidDate;
    }
    return null;
  }

  static int? validateAuthCode(String authCode) {
    if (authCode.length != 6) {
      return _errInvalidAuthCode;
    }
    return null;
  }

  static int? validatePassword(String password) {
    if (password.length != 5) {
      return _errInvalidPassword;
    }
    return null;
  }
}
