/// SUREPAY TCP Protocol Constants
class SurePayConstants {
  static const int defaultPort = 7070;
  static const int connectionTimeoutMs = 10000;
  static const int receiveTimeoutMs = 60000;

  // Message delimiters
  static const int stx = 0x02;
  static const int etx = 0x03;
  static const String fieldSeparator = '|';

  // Function IDs (ASCII)
  static const String funCheckConnection = '0001';
  static const String funGetLastTransaction = '0002';
  static const String funPerformReversal = '0003';
  static const String funPerformRefund = '0004';
  static const String funPerformPurchase = '0005';
  static const String funPurchaseWithClientRef = '0006';
  static const String funReinitialization = '0007';
  static const String funReconciliation = '0008';
  static const String funRefundWithClientRef = '0009';
  static const String funGetTerminalInfo = '0010';
  static const String funAuthorization = '0011';
  static const String funAuthorizationVoid = '0012';
  static const String funAuthorizationExtension = '0013';
  static const String funPurchaseAdvicePartial = '0014';
  static const String funPurchaseAdviceFull = '0015';
  static const String funRefundPassword = '0017';
  static const String funRefundWithClientRefPassword = '0018';
}

/// Transaction status codes
enum TransactionStatus {
  approved,   // 0
  declined,   // 1
  voided,     // 2
  unknown,
}

TransactionStatus parseTransactionStatus(String code) {
  switch (code) {
    case '0': return TransactionStatus.approved;
    case '1': return TransactionStatus.declined;
    case '2': return TransactionStatus.voided;
    default:  return TransactionStatus.unknown;
  }
}
