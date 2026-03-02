import '../models/reconciliation_result.dart';
import '../models/terminal_info.dart';
import '../models/transaction_response.dart';
import '../models/transaction_result.dart';
import '../models/surepay_error.dart';

class ResponseParser {
  static TransactionResult parseTransactionResponse(String payload) {
    if (payload.isEmpty) {
      return const TransactionFailure(SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Empty transaction response payload',
      ));
    }
    final statusChar = payload[0];
    if (statusChar != '0' && statusChar != '1' && statusChar != '2') {
      return TransactionFailure(SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Invalid status indicator: $statusChar',
      ));
    }
    final status = int.parse(statusChar);
    final spaceIdx = payload.indexOf(' ');
    if (spaceIdx < 0 || spaceIdx >= payload.length - 1) {
      return const TransactionFailure(SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Missing pipe-separated fields after status',
      ));
    }
    final fieldsStr = payload.substring(spaceIdx + 1);
    final fields = fieldsStr.split('|');
    if (fields.length != 9) {
      return TransactionFailure(SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Expected 9 pipe-separated fields, got ${fields.length}',
      ));
    }
    return TransactionSuccess(TransactionResponse(
      status: status,
      maskedPan: fields[0],
      schemeName: fields[1],
      dateTime: fields[2],
      authCode: fields[3],
      responseCode: fields[4],
      referenceNo: fields[5],
      merchantId: fields[6],
      amount: fields[7],
      terminalId: fields[8],
    ));
  }

  static ReconciliationResult parseReconciliationResponse(String payload) {
    if (payload.isEmpty) {
      return const ReconciliationFailure(SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Empty reconciliation response payload',
      ));
    }
    final statusChar = payload[0];
    final status = int.tryParse(statusChar);
    if (status == null) {
      return ReconciliationFailure(SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Invalid reconciliation status: $statusChar',
      ));
    }
    final rest = payload.substring(1);
    final fields = rest.split('|');
    if (fields.length != 2) {
      return ReconciliationFailure(SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Expected 2 pipe-separated fields after status, got ${fields.length}',
      ));
    }
    return ReconciliationSuccess(
      status: status,
      matchedCode: fields[0],
      matchedText: fields[1],
    );
  }

  static TerminalInfo parseTerminalInfoResponse(String payload) {
    if (payload.isEmpty) {
      throw const SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Empty terminal info response payload',
      );
    }
    final spaceIdx = payload.indexOf(' ');
    if (spaceIdx < 0 || spaceIdx >= payload.length - 1) {
      throw const SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Missing fields after status in terminal info response',
      );
    }
    final fieldsStr = payload.substring(spaceIdx + 1);
    final fields = fieldsStr.split('|');
    if (fields.length != 4) {
      throw SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Expected 4 pipe-separated fields, got ${fields.length}',
      );
    }
    final simMnc = int.tryParse(fields[3]);
    if (simMnc == null) {
      throw SurePayIntegrationError(
        SurePayIntegrationError.errFailedToReceiveData,
        'Invalid simMnc value: ${fields[3]}',
      );
    }
    return TerminalInfo(
      modelName: fields[0],
      terminalId: fields[1],
      serialNumber: fields[2],
      simMnc: simMnc,
    );
  }
}
