/// Direction of a traffic entry.
enum TrafficDirection { request, response }

/// Represents a single request or response in the traffic log.
class TrafficEntry {
  final DateTime timestamp;
  final TrafficDirection direction;
  final String functionId;
  final String functionName;
  final String rawHex;
  final String decodedPayload;
  final Map<String, String> fields;
  final bool isError;

  const TrafficEntry({
    required this.timestamp,
    required this.direction,
    required this.functionId,
    required this.functionName,
    required this.rawHex,
    required this.decodedPayload,
    this.fields = const {},
    this.isError = false,
  });
}

/// Maps function IDs to human-readable names.
class FunctionNames {
  static const Map<String, String> _map = {
    '0001': 'Check Connection',
    '0002': 'Get Last Transaction',
    '0003': 'Reversal',
    '0004': 'Refund',
    '0005': 'Purchase',
    '0006': 'Purchase + Client Ref',
    '0007': 'Reinitialization',
    '0008': 'Reconciliation',
    '0009': 'Refund + Client Ref',
    '0010': 'Terminal Info',
    '0011': 'Authorization',
    '0012': 'Authorization Void',
    '0013': 'Authorization Extension',
    '0014': 'Purchase Advice (Partial)',
    '0015': 'Purchase Advice (Full)',
    '0017': 'Refund + Password',
    '0018': 'Refund + ClientRef + Password',
  };

  static String nameFor(String id) => _map[id] ?? 'Unknown ($id)';

  /// Function IDs that use the 9-field transaction response format.
  static const Set<String> transactionFunctions = {
    '0002',
    '0003',
    '0004',
    '0005',
    '0006',
    '0009',
    '0011',
    '0012',
    '0013',
    '0014',
    '0015',
    '0017',
    '0018',
  };

  /// Function IDs that use the simple success/error format.
  static const Set<String> simpleFunctions = {'0001', '0007'};

  /// Function IDs that use the reconciliation format.
  static const Set<String> reconciliationFunctions = {'0008'};

  /// Function IDs that use the terminal info format.
  static const Set<String> terminalInfoFunctions = {'0010'};
}
