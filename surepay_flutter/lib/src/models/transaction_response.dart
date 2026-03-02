class TransactionResponse {
  final int status;
  final String maskedPan;
  final String schemeName;
  final String dateTime;
  final String authCode;
  final String responseCode;
  final String referenceNo;
  final String merchantId;
  final String amount;
  final String terminalId;

  const TransactionResponse({
    required this.status,
    required this.maskedPan,
    required this.schemeName,
    required this.dateTime,
    required this.authCode,
    required this.responseCode,
    required this.referenceNo,
    required this.merchantId,
    required this.amount,
    required this.terminalId,
  });

  @override
  String toString() =>
      'TransactionResponse(status: $status, maskedPan: $maskedPan, scheme: $schemeName, amount: $amount, ref: $referenceNo)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionResponse &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          maskedPan == other.maskedPan &&
          schemeName == other.schemeName &&
          dateTime == other.dateTime &&
          authCode == other.authCode &&
          responseCode == other.responseCode &&
          referenceNo == other.referenceNo &&
          merchantId == other.merchantId &&
          amount == other.amount &&
          terminalId == other.terminalId;

  @override
  int get hashCode => Object.hash(
        status,
        maskedPan,
        schemeName,
        dateTime,
        authCode,
        responseCode,
        referenceNo,
        merchantId,
        amount,
        terminalId,
      );
}
